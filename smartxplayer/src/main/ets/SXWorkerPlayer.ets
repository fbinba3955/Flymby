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

import { AudioEntry, PlayerEvent, PlayerState, PlayParams, Speed } from './ISXAudioPlayer';
import { BusinessError } from '@ohos.base';
import { ErrorEvent, JSON, MessageEvents, worker } from '@kit.ArkTS';
import { PlayerCallback, PlayerWorkerRequest, PlayerWorkerResult } from './worker/SXPlayerWorkerHandler';
import { SXBaseAudioPlayer } from './SXBaseAudioPlayer';
import { LogUtil } from './helper/LogUtil';

/**
 * 播放器代理类, 用户将播放器操作封装到线程中执行
 */

export const configLogTag = "CONFIG_LOG"

export class SXWorkerPlayer extends SXBaseAudioPlayer {
  private position: number = -1
  private duration: number = -1
  private callIdTemp = 0
  private pendingPromiseCallback: Map<number, [((value: void | PromiseLike<void>) => void), ((reason?: Object) => void)]> =
    new Map()
  private playerWorker: worker.ThreadWorker
  private audioEntity?: AudioEntry
  private playParams?: PlayParams
  private logger: LogUtil

  constructor(enableLog: boolean) {
    super()
    this.logger = new LogUtil(enableLog, "SXWorkerPlayer")
    this.playerWorker = new worker.ThreadWorker("./worker/SXPlayerWorker.ets",
      { type: 'classic', name: 'sxplayer', shared: false });
    this.playerWorker.onmessage = (e: MessageEvents) => {
      this.handlerResult(e.data as PlayerWorkerResult)
    }
    this.playerWorker.onerror = (e: ErrorEvent) => {
      this.logger.error(`######## Master thread on ERROR : ${JSON.stringify(e)} ########`)
    }
    this.playerWorker.onmessageerror = (e: MessageEvents) => {
      this.logger.error(`######## Master thread on MESSAGE ERROR : ${JSON.stringify(e)} ########`)
    }
    const logConfig: LogConfig = {
      enableLog: enableLog
    }
    const request: PlayerWorkerRequest = {
      callId: -1,
      eventName: configLogTag,
      params: [logConfig]
    }
    this.playerWorker.postMessage(request)
  }

  private handlerResult(result: PlayerWorkerResult) {
    switch (result.eventName) {
      case PlayerCallback.EVENT_CHANGE:
        let event = result.param as PlayerEvent
        this.logger.debug(`Master thread received [EVENT_CHANGE]: ${PlayerEvent[event]}`)
        this.performEventChange(event)
        return
      case PlayerCallback.STATE_CHANGE:
        let state = result.param as PlayerState
        this.logger.debug(`Master thread received [STATE_CHANGE]: ${PlayerState[state]}`)
        this.performStateChange(result.param as PlayerState)
        return
      case PlayerCallback.POSITION_CHANGE:
        this.position = result.param as number
        this.logger.debug(`Master thread received [POSITION_CHANGE]: ${this.position}`)
        this.performPositionUpdate(this.position)
        return
      case PlayerCallback.DURATION_CHANGE:
        this.duration = result.param as number
        this.logger.debug(`Master thread received [DURATION_CHANGE]: ${this.duration}`)
        this.performDurationChange(this.duration)
        return
      case PlayerCallback.PLAY_AUDIO_CHANGE:
        this.audioEntity = result.param as AudioEntry
        this.logger.debug(`Master thread received [PLAY_AUDIO_CHANGE]: ${JSON.stringify(this.audioEntity)}`)
        this.performPlayAudioChange(this.audioEntity)
        return
      case PlayerCallback.ERROR:
        let error = result.param as BusinessError
        this.logger.debug(`Master thread received [ERROR]: ${JSON.stringify(error)}`)
        this.performError(error)
        return
    }
    const callback = this.pendingPromiseCallback.get(result.callId)
    this.pendingPromiseCallback.delete(result.callId)
    if (result.success) {
      callback?.[0]()
    } else {
      callback?.[1]()
    }
  }

  private generateEventId(): number {
    return this.callIdTemp++
  }

  /**
   * 将操作发送到线程中执行
   * @param event 方法名
   * @param params 方法参数
   * @returns 返回值
   */
  private postToWorker(event: Function, ...params: Object[]): Promise<void> {
    const eventId = this.generateEventId()
    return new Promise((resolve, reject) => {
      const request: PlayerWorkerRequest = {
        callId: eventId,
        eventName: event.name,
        params: params
      }
      this.pendingPromiseCallback.set(eventId, [resolve, reject])
      this.playerWorker.postMessage(request)
      this.logger.debug(`Master thread postToWorker: ${JSON.stringify(request)}`)
    })
  }

  play(params: PlayParams): Promise<void> {
    this.playParams = params
    return this.postToWorker(this.play, params)
  }

  pause(): Promise<void> {
    return this.postToWorker(this.pause)
  }

  start(): Promise<void> {
    return this.postToWorker(this.start)
  }

  seek(position: number) {
    return this.postToWorker(this.seek, position)
  }

  stop(): Promise<void> {
    return this.postToWorker(this.stop)
  }

  setSpeed(speed: Speed): Promise<void> {
    return this.postToWorker(this.setSpeed, speed)
  }

  getPosition(): number {
    return this.position
  }

  getDuration(): number {
    return this.duration
  }

  getAudioEntity(): AudioEntry | undefined {
    return this.audioEntity
  }

  getPlayParams(): PlayParams | undefined {
    return this.playParams
  }

  release(): Promise<void> {
    this.audioEntity = undefined
    return this.postToWorker(this.release)
      .then(() => {
        super.release()
      })
  }
}

export interface LogConfig {
  enableLog: boolean
}

