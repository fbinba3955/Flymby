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

import avSession from '@ohos.multimedia.avsession';
import systemDateTime from '@ohos.systemDateTime';
import wantAgent from '@ohos.app.ability.wantAgent';
import { BusinessError } from '@ohos.base';
import ISXAudioPlayer, { PlayerState, PlayParams } from '../ISXAudioPlayer';
import { PlayActionCallback } from '../SXPlayer';
import { LogUtil } from './LogUtil';
import { JSON } from '@kit.ArkTS';

/**
 * AVSession帮助类
 */
export class SXSessionHelper {
  private abilityContext: Context
  private player: ISXAudioPlayer
  private session: avSession.AVSession | null = null
  private abilityName: string
  private bundleName: string
  private playbackState: avSession.AVPlaybackState = {
    state: avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
    loopMode: avSession.LoopMode.LOOP_MODE_SEQUENCE
  }
  private playActionCallback?: PlayActionCallback
  private remoteCasterConnected = false
  private castConnectedCallback?: Callback<avSession.AVCastController | undefined> // 注意处理先连Cast1, 再连Cast2这种场景(而不是先连Cast1, 然后断开)
  private logger: LogUtil

  constructor(abilityContext: Context, player: ISXAudioPlayer, bundleName: string,
    abilityName: string = "EntryAbility", enableLog: boolean) {
    this.abilityContext = abilityContext;
    this.player = player;
    this.bundleName = bundleName
    this.abilityName = abilityName
    this.logger = new LogUtil(enableLog, "SXSessionHelper")
  }

  async onProgramChange(params?: PlayParams) {
    if (params) {
      this.logger.info(`onProgramChange setMetadata: ${JSON.stringify(params)}`)
      await this.setMetadata(params)
      await this.updateFavState(params?.isFavorite == true)
    } else {
      // 一般节目切换时不置空, 仅用于用户真正关闭播放器时置空(例如切换至青少年时需要清除播放器内容)
      setTimeout(() => {
        if (this.player.getState() == PlayerState.STATE_STOPPED) {
          this.setMetadata(null)
          this.logger.info(`onProgramChange setMetadata null}`)
        }
      }, 500)
      this.logger.info(`onProgramChange undefined: ${JSON.stringify(params)}`)
    }
  }

  setCastConnectedCallback(callback: Callback<avSession.AVCastController | undefined> | undefined) {
    this.castConnectedCallback = callback
  }

  private async createSession() {
    this.logger.info(`create AVSession`)
    await this.session?.deactivate()
    await this.session?.destroy()
    // 必须是AbilityContext
    this.session = await avSession.createAVSession(this.abilityContext, 'SX-RADIO-PLAY', 'audio')
      .catch((err: BusinessError) => {
        this.logger.error(`Failed to create avSession: ${JSON.stringify(err)}`)
        return null
      });
    await this.session?.activate()
      .catch((err: BusinessError) => {
        this.logger.error(`Failed to activate avSession: ${JSON.stringify(err)}`)
        return null
      });
    let wantAgentInfo: wantAgent.WantAgentInfo = this.createWantAgent()
    let agent = await wantAgent.getWantAgent(wantAgentInfo)
    await this.session?.setLaunchAbility(agent);
    this.session?.setExtras({ requireAbilityList: ['url-cast'] });
    this.session?.on('outputDeviceChange',
      async (connectState: avSession.ConnectionState, device: avSession.OutputDeviceInfo) => {
        this.logger.info(`User Action [outputDeviceChange] -> device:${JSON.stringify(device)}}`)
        let currentDevice: avSession.DeviceInfo = device?.devices?.[0];
        if (currentDevice.castCategory === avSession.AVCastCategory.CATEGORY_REMOTE &&
          connectState === avSession.ConnectionState.STATE_CONNECTED) { // 设备连接成功
          this.remoteCasterConnected = true
          const castController = await this.session?.getAVCastController();
          this.castConnectedCallback?.(castController)
        } else if ((currentDevice.castCategory === avSession.AVCastCategory.CATEGORY_REMOTE &&
          connectState === avSession.ConnectionState.STATE_DISCONNECTED) ||
          (currentDevice.castCategory === avSession.AVCastCategory.CATEGORY_LOCAL &&
            connectState === avSession.ConnectionState.STATE_CONNECTED)) {
          if (this.remoteCasterConnected) {
            this.session?.stopCasting()
            this.remoteCasterConnected = false
            this.castConnectedCallback?.(undefined)
          }
        }
      })
    this.session?.on('play', () => {
      this.logger.info(`User Action [play]`)
      if (this.player.getState() != PlayerState.STATE_ERROR) {
        this.player.start()
      }
      this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_PLAY)
    });
    this.session?.on('pause', () => {
      this.logger.info(`User Action [pause]`)
      this.player.pause()
      this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_PAUSE)
    });
    this.session?.on('stop', () => {
      this.logger.info(`User Action [stop]`)
      this.player.stop()
      this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_STOP)
    });
    this.session?.on('playNext', () => {
      this.logger.info(`User Action [playNext]`)
      this.playNext()
    });
    this.session?.on('playPrevious', () => {
      this.logger.info(`User Action [playPrevious]`)
      this.playPrevious()
    });
    this.session?.on('fastForward', () => {
      this.logger.info(`User Action [fastForward]`)
      this.player.seek(this.player.getPosition() + 15000)
    });
    this.session?.on('rewind', () => {
      this.logger.info(`User Action [rewind]`)
      this.player.seek(this.player.getPosition() - 15000)
    });

    this.session?.on('seek', (time) => {
      this.logger.info(`User Action [seek] -> time:${time}}`)
      if (this.player.getPosition() > 0 && (this.player.getState() == PlayerState.STATE_PREPARED
        || this.player.getState() == PlayerState.STATE_PLAYING
        || this.player.getState() == PlayerState.STATE_PAUSED)) {
        if (this.player?.getPlayParams()?.isLive == true) {
          this.resumeLivePosition()
          return
        }
        this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_BUFFERING, time)
        this.player.seek(time)
      }
    });
    this.session?.on('toggleFavorite', (assetId) => {
      this.logger.info(`User Action [toggleFavorite] -> assetId:${assetId}}`)
      this.playActionCallback?.onToggleFavorite?.(assetId)
      this.updateFavState(!this.playbackState.isFavorite)
    })
  }

  setPlayActionCallback(callback?: PlayActionCallback): void {
    this.playActionCallback = callback
  }

  private createWantAgent(): wantAgent.WantAgentInfo {
    return {
      wants: [
        {
          bundleName: this.bundleName,
          abilityName: this.abilityName
        }
      ],
      operationType: wantAgent.OperationType.START_ABILITY,
      requestCode: 0,
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
    };
  }

  private playPrevious() {
    if (this.player.getPlayParams()?.hasPrevious == true) {
      this.playActionCallback?.onPlayPrevious?.()
      this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_PAUSE)
    }
  }

  private playNext() {
    if (this.player.getPlayParams()?.hasNext == true) {
      this.playActionCallback?.onPlayNext?.()
      this.setPlaybackState(avSession.PlaybackState.PLAYBACK_STATE_PAUSE)
    }
  }

  private async setMetadata(params: PlayParams | null) {
    if (!this.session) {
      await this.createSession()
    }
    let metadata = params?.metaData
    if (!metadata) {
      await this.session?.setAVMetadata({ assetId: " " }) // assetId: ' '(有一个空格) -> 关闭通知栏播放器 (assetId不能是'')
      this.logger.info(`closed avSession controller !!!`)
      return
    }
    if (!metadata.filter) {
      metadata.filter = avSession.ProtocolType.TYPE_LOCAL | avSession.ProtocolType.TYPE_CAST_PLUS_STREAM |
      avSession.ProtocolType.TYPE_DLNA
    }
    if (!metadata.duration) {
      let duration = this.player.getDuration()
      metadata.duration = duration > 0 ? duration : 0
    }
    if (!metadata.previousAssetId && this.player.getPlayParams()?.hasPrevious == true) {
      metadata.previousAssetId = "thereIsPreviousItem"
    }
    if (!metadata.nextAssetId && this.player.getPlayParams()?.hasNext == true) {
      metadata.nextAssetId = "thereIsNextItem"
    }
    this.session?.setAVMetadata(metadata)
    this.logger.info(`avSession set metadata: ${JSON.stringify(metadata)}`)
  }

  async updatePlayManagerState(state: PlayerState) {
    let sessionPlayState: avSession.PlaybackState
    switch (state) {
      case PlayerState.STATE_PREPARING:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_PREPARE
        break
      case PlayerState.STATE_PREPARED:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_PAUSE
        break
      case PlayerState.STATE_PLAYING:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_PLAY
        break
      case PlayerState.STATE_PAUSED:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_PAUSE
        break
      case PlayerState.STATE_BUFFERING:
      case PlayerState.STATE_SEEKING:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_BUFFERING
        break
      case PlayerState.STATE_STOPPED:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_PAUSE
        break
      case PlayerState.STATE_COMPLETED:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_COMPLETED
        break
      case PlayerState.STATE_ERROR:
        sessionPlayState = avSession.PlaybackState.PLAYBACK_STATE_ERROR
        break
      default:
      // 其他状态不更新
        return
    }

    this.setPlaybackState(sessionPlayState)
  }

  private async setPlaybackState(state: avSession.PlaybackState, seekPosition?: number) {
    if (!this.session) {
      await this.createSession()
    }
    if (this.playbackState.state == state) {
      return
    }
    let position = seekPosition ?? this.player.getPosition()
    if (position < 0) {
      // position会被avSessionPlayer认定为直播流
      return
    }

    this.playbackState.position = {
      elapsedTime: position,
      updateTime: systemDateTime.getTime()
    }
    this.playbackState.state = state
    this.session?.setAVPlaybackState(this.playbackState)
    this.logger.debug(`setPlaybackState: ${JSON.stringify(this.playbackState)}`)
  }

  private async updateFavState(isFav: boolean) {
    if (!this.session) {
      await this.createSession()
    }
    this.playbackState.isFavorite = isFav
    this.session?.setAVPlaybackState(this.playbackState)
  }

  // 用户disable直播流时的seek
  private async resumeLivePosition() {
    if (!this.session) {
      await this.createSession()
    }
    let position = this.player.getPosition()
    if (position < 0) {
      // position小于0会被avSessionPlayer认定为直播流
      return
    }

    this.playbackState.position = {
      elapsedTime: position,
      updateTime: systemDateTime.getTime()
    }
    this.session?.setAVPlaybackState(this.playbackState)
  }

  async release() {
    this.castConnectedCallback = undefined
    await this.session?.deactivate()
    await this.session?.destroy()
    this.logger.debug(`avSession released}`)
  }
}