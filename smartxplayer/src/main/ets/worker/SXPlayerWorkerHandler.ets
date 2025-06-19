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

import { LogUtil } from '../helper/LogUtil'
import ISXAudioPlayer, { PlayerEvent, PlayerState, PlayParams, Speed } from '../ISXAudioPlayer'

/**
 * Player线程交互帮助类, 工作于子线程中, 用于接收主线程指令, 并进行转发.
 */
export class SXPlayerWorkerHandler {
  private player: ISXAudioPlayer
  private callback: ((result: PlayerWorkerResult) => void)
  private logger: LogUtil

  constructor(player: ISXAudioPlayer, enableLog: boolean, callback: ((result: PlayerWorkerResult) => void)) {
    this.player = player
    this.callback = callback
    this.logger = new LogUtil(enableLog, "SXPlayerWorkerHandler")
    this.watchCallbacks()
  }

  private watchCallbacks() {
    this.player.on('eventChange', (event) => {
      this.logger.debug(`Thread player callback [eventChange]-> ${PlayerEvent[event]}`)
      this.onSuccess(PlayerCallback.EVENT_CHANGE, -1, event)
    })
    this.player.on('stateChange', (state) => {
      this.logger.debug(`Thread player callback [stateChange]-> ${PlayerState[state]}`)
      this.onSuccess(PlayerCallback.STATE_CHANGE, -1, state)
    })
    this.player.on('positionUpdate', (position) => {
      this.logger.debug(`Thread player callback [positionUpdate]-> ${position}`)
      this.onSuccess(PlayerCallback.POSITION_CHANGE, -1, position)
    })
    this.player.on('durationChange', (duration) => {
      this.logger.debug(`Thread player callback [durationChange]-> ${duration}`)
      this.onSuccess(PlayerCallback.DURATION_CHANGE, -1, duration)
    })
    this.player.on('playAudioChange', (audio) => {
      this.logger.debug(`Thread player callback [playAudioChange]-> ${JSON.stringify(audio)}`)
      this.onSuccess(PlayerCallback.PLAY_AUDIO_CHANGE, -1, audio)
    })
    this.player.on('error', (error) => {
      this.logger.debug(`Thread player callback [error]-> ${JSON.stringify(error)}`)
      this.onSuccess(PlayerCallback.ERROR, -1, error)
    })
  }

  async handle(request: PlayerWorkerRequest) {
    const eventName = request.eventName
    try {
      switch (eventName) {
        case this.player.play.name:
          await this.player.play(request.params[0] as PlayParams)
          break
        case this.player.pause.name:
          await this.player.pause()
          break
        case this.player.start.name:
          await this.player.start()
          break
        case this.player.seek.name:
          await this.player.seek(request.params[0] as number)
          break
        case this.player.stop.name:
          await this.player.stop()
          break
        case this.player.setSpeed.name:
          await this.player.setSpeed(request.params[0] as Speed)
          break
        case this.player.release.name:
          await this.player.release()
          break
        default:
          throw Error(`Player thread method not implemented:${JSON.stringify(request)}`)
      }
      this.onSuccess(request.eventName, request.callId)
    } catch (e) {
      this.onFailed(request.eventName, request.callId, e)
    }
  }

  private onSuccess(eventName: string, eventId: number, param?: Object) {
    this.callback({
      eventName: eventName,
      callId: eventId,
      success: true,
      param: param
    })
  }

  private onFailed(eventName: string, eventId: number, error: Object) {
    this.logger.error(`Thread handled failed-> action:${eventName}, eventId:${eventId}, error:${JSON.stringify(error)}}`)
    this.callback({
      eventName: eventName,
      callId: eventId,
      success: false,
      param: error
    })
  }
}

export interface PlayerWorkerRequest {
  eventName: string
  callId: number
  params: Object[]
}

export interface PlayerWorkerResult {
  eventName: string
  callId: number
  success: boolean // on
  param?: Object // return param
}

export enum PlayerCallback {
  EVENT_CHANGE = "EVENT_CHANGE",
  STATE_CHANGE = "STATE_CHANGE",
  POSITION_CHANGE = "POSITION_CHANGE",
  DURATION_CHANGE = "DURATION_CHANGE",
  PLAY_AUDIO_CHANGE = "PLAY_AUDIO_CHANGE",
  ERROR = "ERROR"
}