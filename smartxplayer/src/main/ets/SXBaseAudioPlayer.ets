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

import { AudioEntry, ISXAudioPlayer, PlayerEvent, PlayerState, PlayParams, Speed } from './ISXAudioPlayer';
import { BusinessError, Callback } from '@ohos.base';
import { List } from '@kit.ArkTS';

/**
 * 基础播放器
 */
export abstract class SXBaseAudioPlayer implements ISXAudioPlayer {
  private state: PlayerState = PlayerState.STATE_IDLE
  private onEventChange: List<Callback<PlayerEvent>> = new List()
  private onStateChange: List<Callback<PlayerState>> = new List()
  private onPositionChange: List<Callback<number>> = new List()
  private onDurationChange: List<Callback<number>> = new List()
  private onPlayAudioChange: List<Callback<AudioEntry | undefined>> = new List()
  private onError: List<Callback<BusinessError>> = new List()

  abstract play(params: PlayParams): Promise<void>

  abstract start(): Promise<void>

  abstract seek(position: number): Promise<void>

  abstract pause(): Promise<void>

  abstract setSpeed(speed: Speed): Promise<void>

  abstract stop(): Promise<void>

  abstract getAudioEntity(): AudioEntry | undefined

  abstract getPlayParams(): PlayParams | undefined

  abstract getPosition(): number

  abstract getDuration(): number

  getState(): PlayerState {
    return this.state
  }

  on(type: 'eventChange', callback?: Callback<PlayerEvent>): void;


  on(type: 'stateChange', callback?: Callback<PlayerState>): void;


  on(type: 'positionUpdate', callback?: Callback<number>): void;


  on(type: 'durationChange', callback?: Callback<number>): void;


  on(type: 'playAudioChange', callback?: Callback<AudioEntry | undefined>): void;


  on(type: 'error', callback?: Callback<BusinessError>): void;

  on(type: 'eventChange' | 'stateChange' | 'positionUpdate' | 'durationChange' | 'playAudioChange' | 'error',
    callback?: Callback<PlayerEvent> | Callback<PlayerState> | Callback<number> | Callback<AudioEntry | undefined> | Callback<BusinessError<void>>): void {
    switch (type) {
      case 'eventChange':
        this.onEventChange.add(callback as Callback<PlayerEvent>)
        break
      case 'stateChange':
        this.onStateChange.add(callback as Callback<PlayerState>)
        break
      case 'positionUpdate':
        this.onPositionChange.add(callback as Callback<number>)
        break
      case 'durationChange':
        this.onDurationChange.add(callback as Callback<number>)
        break
      case 'playAudioChange':
        this.onPlayAudioChange.add(callback as Callback<AudioEntry | undefined>)
        break
      case 'error':
        this.onError.add(callback as Callback<BusinessError>)
        break
      default:
    }
  }

  off(type: 'eventChange', callback?: Callback<PlayerEvent>): void;


  off(type: 'stateChange', callback?: Callback<PlayerState>): void;


  off(type: 'positionUpdate', callback?: Callback<number>): void;


  off(type: 'durationChange', callback?: Callback<number>): void;


  off(type: 'playAudioChange', callback?: Callback<AudioEntry | undefined>): void;


  off(type: 'error', callback?: Callback<BusinessError>): void;

  off(type: 'eventChange' | 'stateChange' | 'positionUpdate' | 'durationChange' | 'playAudioChange' | 'error',
    callback?: Callback<PlayerEvent> | Callback<PlayerState> | Callback<number> | Callback<AudioEntry | undefined> | Callback<BusinessError<void>>): void {
    switch (type) {
      case 'eventChange':
        this.onEventChange.remove(callback as Callback<PlayerEvent>)
        break
      case 'stateChange':
        this.onStateChange.remove(callback as Callback<PlayerState>)
        break
      case 'positionUpdate':
        this.onPositionChange.remove(callback as Callback<number>)
        break
      case 'durationChange':
        this.onDurationChange.remove(callback as Callback<number>)
        break
      case 'playAudioChange':
        this.onPlayAudioChange.remove(callback as Callback<AudioEntry | undefined>)
        break
      case 'error':
        this.onError.remove(callback as Callback<BusinessError>)
        break
      default:
    }
  }

  performEventChange(event: PlayerEvent) {
    this.onEventChange.forEach((item) => item?.(event))
  }

  performStateChange(state: PlayerState) {
    this.state = state
    this.onStateChange.forEach((item) => item?.(state))
  }

  performPositionUpdate(position: number) {
    this.onPositionChange.forEach((item) => item?.(position))
  }

  performDurationChange(duration: number) {
    this.onDurationChange.forEach((item) => item?.(duration))
  }

  performPlayAudioChange(audio?: AudioEntry) {
    this.onPlayAudioChange.forEach((item) => item?.(audio))
  }

  performError(error: BusinessError) {
    this.onError.forEach((item) => item?.(error))
  }

  async release(): Promise<void> {
    this.onEventChange.clear()
    this.onStateChange.clear()
    this.onPositionChange.clear()
    this.onDurationChange.clear()
    this.onPlayAudioChange.clear()
    this.onError.clear()
  }
}