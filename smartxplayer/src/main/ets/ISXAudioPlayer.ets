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

import { BusinessError, Callback } from '@ohos.base';
import { media } from '@kit.MediaKit';
import { avSession } from '@kit.AVSessionKit';

/**
 * SXPlayer对外接口
 */
export interface ISXAudioPlayer {

  /**
   * 开始播放, 设置url, 调用此方法后会开始prepare
   * @param audioEntry 音频地址列表, 第一条为首选流, 其他为备选流. 一旦首选流播放失败会尝试使用备选流进行播放.
   * @param playWhenPrepared 是否在Prepare以后立即播放.
   * @param startPosition 起始播放进度
   */
  play(params: PlayParams): Promise<void>

  /**
   * 暂停播放
   */
  pause(): Promise<void> // playing -> paused

  /**
   * prepared或者paused之后调用此方法可以开始播放
   */
  start(): Promise<void> // prepared/paused -> playing

  /**
   * seek到相应位置
   * @param position 进度(毫秒)
   */
  seek(position: number): Promise<void> // seek_start -> seek_done

  /**
   * 设置播放速度
   * @param speed 播放速度
   */
  setSpeed(speed: Speed): Promise<void>

  /**
   * 手动停止播放, 停止后播放地址被清除, 需要重新设置播放地址才可以再次播放
   * @returns
   */
  stop(): Promise<void>

  /**
   * release后状态不会再发生迁移, 该实例不应该被再次使用
   */
  release(): Promise<void>

  on(type: 'eventChange', callback?: Callback<PlayerEvent>): void

  off(type: 'eventChange', callback?: Callback<PlayerEvent>): void

  on(type: 'stateChange', callback?: Callback<PlayerState>): void

  off(type: 'stateChange', callback?: Callback<PlayerState>): void

  on(type: 'positionUpdate', callback?: Callback<number>): void

  off(type: 'positionUpdate', callback?: Callback<number>): void

  on(type: 'durationChange', callback?: Callback<number>): void

  off(type: 'durationChange', callback?: Callback<number>): void

  on(type: 'playAudioChange', callback?: Callback<AudioEntry | undefined>): void

  off(type: 'playAudioChange', callback?: Callback<AudioEntry | undefined>): void

  on(type: 'error', callback?: Callback<BusinessError>): void

  off(type: 'error', callback?: Callback<BusinessError>): void

  /**
   * 获取当前播放位置
   * @returns 毫秒
   */
  getPosition(): number

  /**
   * 获取音频总长度
   * @returns 毫秒
   */
  getDuration(): number

  /**
   * 获取当前播放状态
   * @returns
   */
  getState(): PlayerState

  /**
   * 获取当前播放的Url
   * @returns
   */
  getAudioEntity(): AudioEntry | undefined

  getPlayParams(): PlayParams | undefined
}

export default ISXAudioPlayer;

export interface PlayParams {
  /**
   * 音频地址列表, 第一条为首选流, 其他为备选流. 一旦首选流播放失败会尝试使用备选流进行播放.
   */
  audioEntry: AudioEntry[]
  /**
   * playWhenPrepared 是否在Prepare以后立即播放.
   */
  playWhenPrepared?: boolean
  /**
   * 起始播放位置
   */
  startPosition?: number
  /**
   * 播放倍速
   */
  playSpeed?: Speed
  hasPrevious: boolean
  hasNext: boolean
  isLive: boolean
  metaData?: avSession.AVMetadata
  isFavorite?: boolean
}

export enum PlayerState {
  STATE_INITIALIZING = 1 << 10,
  STATE_INITIALIZED = 1 << 11,
  STATE_PREPARING = 1 << 12,
  STATE_PREPARED = 1 << 13,
  STATE_PLAYING = 1 << 14,
  STATE_PAUSED = 1 << 15,
  STATE_BUFFERING = 1 << 16,
  STATE_SEEKING = 1 << 17,
  STATE_STOPPED = 1 << 18,
  STATE_COMPLETED = 1 << 19,
  STATE_ERROR = 1 << 20,
  STATE_IDLE = 1 << 21,
}

export enum PlayerEvent {
  EVENT_INIT_START = 4 << 10,
  EVENT_INIT_DONE = 4 << 11,
  EVENT_PREPARE_START = 4 << 12,
  EVENT_PREPARE_DONE = 4 << 13,
  EVENT_START = 4 << 14, // prepare之后第一次进入播放状态时
  EVENT_PAUSE = 4 << 15,
  EVENT_PLAY = 4 << 16,
  EVENT_SEEK_START = 4 << 17,
  EVENT_SEEK_DONE = 4 << 18,
  EVENT_BUFFER_START = 4 << 19,
  EVENT_BUFFER_DONE = 4 << 20,
  EVENT_STOP = 4 << 21,
  EVENT_ERROR = 4 << 22,
  EVENT_COMPLETE = 4 << 23,
  EVENT_RELEASE = 4 << 24,
}


export enum Speed {

  SPEED_0_125_X = 0.125,

  SPEED_0_25_X = 0.25,

  SPEED_0_50_X = 0.50,

  SPEED_0_75_X = 0.75,

  SPEED_1_00_X = 1.0,

  SPEED_1_25_X = 1.25,

  SPEED_1_50_X = 1.50,

  SPEED_1_75_X = 1.75,

  SPEED_2_00_X = 2.0,

  SPEED_3_00_X = 3.0
}

export interface AudioEntry {
  /**
   * 网络音频url
   */
  url?: string
  /**
   * 本地文件
   * https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-media#avfiledescriptor9
   */
  fd?: media.AVFileDescriptor
}