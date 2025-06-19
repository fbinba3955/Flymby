/*
 * Copyright (c) 2025 Shanghai Microphone Culture Media Co., Ltd. All rights reserved.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { BusinessError, Callback } from '@ohos.base'
import { SXSessionHelper } from './helper/SXSessionHelper'
import { avSession } from '@kit.AVSessionKit'
import { SXBaseAudioPlayer } from './SXBaseAudioPlayer'
import ISXAudioPlayer, { AudioEntry, PlayerEvent, PlayerState, PlayParams, Speed } from './ISXAudioPlayer'
import { SXWorkerPlayer } from './SXWorkerPlayer'
import { SXCastPlayer } from './SXCastPlayer'
import { wantAgent } from '@kit.AbilityKit'
import { backgroundTaskManager } from '@kit.BackgroundTasksKit'
import { LogUtil } from './helper/LogUtil'
import { JSON } from '@kit.ArkTS'

/**
 * SXPlayer, 实现播放器主体功能, 提供对外接口.
 * 最终播放实现在子线程中完成. 由于鸿蒙ThreadWorker的实现方式限制, 当前子线程播放器仅支持单一实例.
 */
export class SXPlayer extends SXBaseAudioPlayer {
  private avPlayer: ISXAudioPlayer
  private castPlayer?: ISXAudioPlayer
  private avSessionHelper: SXSessionHelper
  private castController: avSession.AVCastController | undefined = undefined;
  private backgroundTaskHelper?: BackgroundTaskHelper
  private params?: PlayParams
  private speed: Speed = Speed.SPEED_1_00_X
  private logger: LogUtil
  private config: SXPlayerConfig
  private castChangeCallback: Callback<avSession.AVCastController | undefined> = (controller) => {
    this.onCastControllerChanged(controller)
  }
  private playActionCallback?: PlayActionCallback
  private proxyEventChange?: Callback<PlayerEvent> = (event) => {
    this.performEventChange(event)
  }
  private proxyStateChange?: Callback<PlayerState> = (state) => {
    if (state == PlayerState.STATE_PREPARED) {
      this.avSessionHelper.onProgramChange(this.params)
    } else if (state == PlayerState.STATE_PLAYING) {
      this.backgroundTaskHelper?.startContinuousTask()
    } else {
      this.backgroundTaskHelper?.stopContinuousTask()
    }
    this.avSessionHelper.updatePlayManagerState(state)
    this.performStateChange(state)
  }
  private proxyPositionChange?: Callback<number> = (position) => {
    this.performPositionUpdate(position)
  }
  private proxyDurationChange?: Callback<number> = (duration) => {
    this.performDurationChange(duration)
  }
  private proxyPlayAudioChange?: Callback<AudioEntry | undefined> = (audio) => {
    this.performPlayAudioChange(audio)
  }
  private proxyError?: Callback<BusinessError> = (error) => {
    this.performError(error)
  }

  /**
   * 构造SXPlayer
   * @param abilityContext 必须是AbilityContext
   * @param config 播放器配置
   */
  constructor(abilityContext: Context, config: SXPlayerConfig) {
    super()
    this.config = config
    this.avPlayer = new SXWorkerPlayer(config.enableLog)
    this.avPlayer.on('eventChange', this.proxyEventChange)
    this.avPlayer.on('stateChange', this.proxyStateChange)
    this.avPlayer.on('positionUpdate', this.proxyPositionChange)
    this.avPlayer.on('durationChange', this.proxyDurationChange)
    this.avPlayer.on('playAudioChange', this.proxyPlayAudioChange)
    this.avPlayer.on('error', this.proxyError)
    this.playActionCallback = config.playActionCallback
    this.avSessionHelper =
      new SXSessionHelper(abilityContext, this.avPlayer, config.bundleName, config.abilityName, config.enableLog)
    this.avSessionHelper.setCastConnectedCallback(this.castChangeCallback)
    this.avSessionHelper.setPlayActionCallback(config.playActionCallback)
    this.backgroundTaskHelper = new BackgroundTaskHelper(abilityContext, config.bundleName, config.abilityName)
    this.logger = new LogUtil(config.enableLog, "SXPlayer")
    this.logger.info(`create sxplayer instance: ${JSON.stringify(this)}`)
  }

  private async onCastControllerChanged(castController: avSession.AVCastController | undefined) {
    if (castController) {
      this.castController = castController
      this.resetCastActions()
      await this.avPlayer.stop()
      this.prepareCastPlayer(castController)
      if (this.params) {
        await this.play({
          audioEntry: this.params.audioEntry,
          playWhenPrepared: true,
          playSpeed: this.speed,
          startPosition: this.avPlayer.getPosition(),
          hasPrevious: this.params.hasPrevious,
          hasNext: this.params.hasNext,
          isLive: this.params.isLive,
          isFavorite: this.params.isFavorite,
          metaData: this.params.metaData,
        })
      }
    } else {
      const position = this.castPlayer?.getPosition()
      await this.castPlayer?.stop()
      this.releaseCastPlayer()
      if (this.params) {
        await this.play({
          audioEntry: this.params.audioEntry,
          playWhenPrepared: true,
          playSpeed: this.speed,
          startPosition: position,
          hasPrevious: this.params.hasPrevious,
          hasNext: this.params.hasNext,
          isLive: this.params.isLive,
          isFavorite: this.params.isFavorite,
          metaData: this.params.metaData,
        })
      }
      this.castController = undefined
    }
  }

  private resetCastActions() {
    if (this.params?.hasPrevious) {
      this.castController?.off('playPrevious')
      this.castController?.on('playPrevious', () => {
        this.playActionCallback?.onPlayPrevious()
      })
    } else {
      this.castController?.off('playPrevious')
    }
    if (this.params?.hasNext) {
      this.castController?.off('playNext')
      this.castController?.on('playNext', () => {
        this.playActionCallback?.onPlayNext
      })
    } else {
      this.castController?.off('playNext')
    }
  }

  private releaseCastPlayer() {
    this.logger.info(`releaseCastPlayer`)
    this.castController?.off('playNext')
    this.castController?.off('playPrevious')
    this.castPlayer?.release()
    this.castPlayer = undefined
  }

  private prepareCastPlayer(controller: avSession.AVCastController) {
    this.castPlayer = new SXCastPlayer(controller, this.config.enableLog)
    this.logger.info(`prepareCastPlayer: ${JSON.stringify(this.castPlayer)}`)
    this.castPlayer.on('eventChange', this.proxyEventChange)
    this.castPlayer.on('stateChange', this.proxyStateChange)
    this.castPlayer.on('positionUpdate', this.proxyPositionChange)
    this.castPlayer.on('durationChange', this.proxyDurationChange)
    this.castPlayer.on('playAudioChange', this.proxyPlayAudioChange)
    this.castPlayer.on('error', this.proxyError)
  }

  play(params: PlayParams): Promise<void> {
    this.logger.info(`>>>>  play: ${JSON.stringify(this.params)}`)
    this.params = params
    this.speed = params.playSpeed ?? Speed.SPEED_1_00_X
    if (this.castPlayer) {
      this.resetCastActions()
      return this.castPlayer.play(params)
    }
    return this.avPlayer.play(params)
  }

  pause(): Promise<void> {
    this.logger.info(`>>>>  pause`)
    if (this.castPlayer) {
      return this.castPlayer.pause()
    }
    return this.avPlayer.pause()
  }

  start(): Promise<void> {
    this.logger.info(`>>>>  start`)
    if (this.castPlayer) {
      return this.castPlayer.start()
    }
    return this.avPlayer.start()
  }

  seek(position: number): Promise<void> {
    this.logger.info(`>>>> seek: ${position}`)
    if (this.castPlayer) {
      return this.castPlayer.seek(position)
    }
    return this.avPlayer.seek(position)
  }

  setSpeed(speed: Speed): Promise<void> {
    this.logger.info(`>>>> setSpeed: ${Speed[speed]}`)
    this.speed = speed
    if (this.castPlayer) {
      return this.castPlayer.setSpeed(speed)
    }
    return this.avPlayer.setSpeed(speed)
  }

  stop(): Promise<void> {
    this.logger.info(`>>>> stop`)
    if (this.castPlayer) {
      return this.castPlayer.stop()
    }
    return this.avPlayer.stop()
  }

  getPosition(): number {
    if (this.castPlayer) {
      return this.castPlayer.getPosition()
    }
    return this.avPlayer.getPosition()
  }

  getDuration(): number {
    if (this.castPlayer) {
      return this.castPlayer.getDuration()
    }
    return this.avPlayer.getDuration()
  }

  getState(): PlayerState {
    if (this.castPlayer) {
      return this.castPlayer.getState()
    }
    return this.avPlayer.getState()
  }

  getAudioEntity(): AudioEntry | undefined {
    if (this.castPlayer) {
      return this.castPlayer.getAudioEntity()
    }
    return this.avPlayer.getAudioEntity()
  }

  getPlayParams(): PlayParams | undefined {
    return this.params
  }

  async release(): Promise<void> {
    this.logger.info(`>>>> release`)
    await this.avSessionHelper.release()
    this.backgroundTaskHelper?.stopContinuousTask()
    this.playActionCallback = undefined
    if (this.castPlayer) {
      await this.castPlayer.release()
    }
    await this.avPlayer.release()
    return super.release()
  }
}

export interface SXPlayerConfig {
  /**
   * 是否输出日志
   */
  enableLog: boolean;

  /**
   * 用于构建Want对象.
   * 启动Ability所在的应用Bundle名称。
   * [https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-app-ability-want]
   * e.g. fm.qingting.sxplayer.demo
   */
  bundleName: string;

  /**
   * 用于构建Want对象.
   * 表示待启动Ability名称。如果在Want中该字段同时指定了BundleName和AbilityName，则Want可以直接匹配到指定的Ability。AbilityName需要在一个应用的范围内保证唯一。
   * e.g. "EntryAbility"
   */
  abilityName: string;

  /**
   * avSession控制栏用户点击上一首/下一首按钮时的回调, 开发者应该在回调中播放上一首/下一首.
   */
  playActionCallback: PlayActionCallback;
}

export interface PlayActionCallback {
  onPlayPrevious: () => void
  onPlayNext: () => void
  onToggleFavorite: (assetId: string) => void
}

class BackgroundTaskHelper {
  private context: Context
  private abilityName: string
  private bundleName: string
  private startBackgroundTask = false
  private logger: LogUtil = new LogUtil(true, "BackgroundTaskHelper")

  constructor(context: Context, bundleName: string, abilityName: string = "EntryAbility") {
    this.context = context
    this.bundleName = bundleName
    this.abilityName = abilityName
  }

  createWantAgent(): wantAgent.WantAgentInfo {
    this.logger.info(`background Task createWantAgent-> bundleName:${this.bundleName}, abilityName:${this.abilityName}`)
    return {
      // 点击通知后，将要执行的动作列表
      wants: [
        {
          bundleName: this.bundleName,
          abilityName: this.abilityName
        }
      ],
      // 点击通知后，动作类型
      operationType: wantAgent.OperationType.START_ABILITY,
      // 使用者自定义的一个私有值
      requestCode: 0,
      // 点击通知后，动作执行属性
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
    };
  }

  async realStartContinuousTask() {
    this.logger.info('start Background Task')
    try {
      this.startBackgroundTask = true
      let wantAgentInfo: wantAgent.WantAgentInfo = this.createWantAgent()
      let wantAgentObj = await wantAgent.getWantAgent(wantAgentInfo)
      await backgroundTaskManager.startBackgroundRunning(this.context,
        backgroundTaskManager.BackgroundMode.AUDIO_PLAYBACK,
        wantAgentObj)
    } catch (e) {
      this.startBackgroundTask = false
      this.logger.warn('start Background Task Failed !!!')
    }
  }

  async startContinuousTask() {
    if (this.startBackgroundTask) {
      return
    }
    this.startBackgroundTask = true
    await this.realStartContinuousTask()
  }

  async stopContinuousTask() {
    if (this.startBackgroundTask) {
      this.logger.info('stop Background Task')
      try {
        await backgroundTaskManager.stopBackgroundRunning(this.context)
        this.startBackgroundTask = false
      } catch (e) {
        this.logger.warn(`-> stop <- Background Task Failed !!!`)
      }
    }
  }
}