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
import media from '@ohos.multimedia.media';
import { BusinessError } from '@ohos.base';
import audio from '@ohos.multimedia.audio';
import { SXBaseAudioPlayer } from './SXBaseAudioPlayer';
import { LogUtil } from './helper/LogUtil';
import { JSON } from '@kit.ArkTS';

const DEFAULT_POSITION_INTERVAL: number = 1000

/**
 * SXPlayer最终实现类, 内部实现为avplayer
 * 内部的工作线程为子线程, 如果需要可以在主线程单独构建实例, 此时则工作于主线程
 */
export class SXAudioPlayer extends SXBaseAudioPlayer {
  private avPlayer?: media.AVPlayer = undefined
  private playParams?: PlayParams
  private audioEntry?: AudioEntry
  private logger: LogUtil

  constructor(enableLog: boolean) {
    super();
    this.logger = new LogUtil(enableLog, "SXAudioPlayer");
  }

  private async init(): Promise<void> {
    this.logger.info('init start')
    if (this.avPlayer) {
      if (this.getState() < PlayerState.STATE_STOPPED) {
        await this.avPlayer!.stop()
        this.performEventChange(PlayerEvent.EVENT_STOP)
      }
      this.avPlayer!.reset()
      this.avPlayer!.off("timeUpdate")
      this.avPlayer!.off("durationUpdate")
      this.avPlayer!.off("stateChange")
      this.avPlayer!.off("seekDone")
      this.avPlayer!.off("audioInterrupt")
      this.avPlayer!.off("error")
      this.avPlayer!.off("audioOutputDeviceChangeWithInfo")
      this.avPlayer!.release()
      this.avPlayer = undefined
    }
    this.performEventChange(PlayerEvent.EVENT_INIT_START)
    this.avPlayer = await media.createAVPlayer()
    let lastUpdateTime: number = 0
    let audioDuration: number = -1
    if (this.avPlayer == null) {
      this.performEventChange(PlayerEvent.EVENT_ERROR)
      return
    }
    this.performEventChange(PlayerEvent.EVENT_INIT_DONE)
    this.avPlayer.on('timeUpdate', (time: number) => {
      if (lastUpdateTime == 0) {
        this.performPositionUpdate(time)
        lastUpdateTime = time
      } else if (Math.abs(time - lastUpdateTime) >= DEFAULT_POSITION_INTERVAL) {
        this.performPositionUpdate(time)
        lastUpdateTime = time
      } else if (time == audioDuration) {
        this.performPositionUpdate(time)
        lastUpdateTime = time
      }
    })
    this.avPlayer.on('audioInterrupt', (info: audio.InterruptEvent) => {
      this.onAudioInterrupt(info)
    });
    this.avPlayer.on('durationUpdate', (duration: number) => {
      audioDuration = duration
      this.performDurationChange(duration)
    });
    this.avPlayer.on('seekDone', (position: number) => {
      this.performPositionUpdate(position)
      this.performEventChange(PlayerEvent.EVENT_SEEK_DONE)
    });
    this.avPlayer.on('error', (error: BusinessError) => {
      let nextAudio = this.getNextAvailableUrl()
      if (nextAudio) {
        this.init()
          .then(() => {
            this.setPlayAudio(nextAudio!)
          })
          .catch((error: BusinessError) => {
            this.performError(error)
          })
      } else {
        this.performEventChange(PlayerEvent.EVENT_ERROR)
        this.performError(error)
      }
    });
    this.avPlayer.on('stateChange', async (state: media.AVPlayerState) => {
      switch (state.toString()) {
        case 'idle':
          this.performStateChange(PlayerState.STATE_STOPPED)
          break;
        case 'initialized':
          this.performEventChange(PlayerEvent.EVENT_PREPARE_START)
          this.avPlayer!.audioRendererInfo = { usage: audio.StreamUsage.STREAM_USAGE_AUDIOBOOK, rendererFlags: 0 }
          await this.avPlayer!.prepare();
          break;
        case 'prepared':
          this.performEventChange(PlayerEvent.EVENT_PREPARE_DONE)
          if (this.playParams?.startPosition && this.getDuration() - this.playParams!.startPosition > 10 * 1000) {
            await this.seek(this.playParams?.startPosition)
          }
          if (this.playParams?.playSpeed && this.playParams?.isLive != true) {
            this.setSpeed(this.playParams?.playSpeed)
          }
          if (this.playParams?.playWhenPrepared != false) {
            await this.start()
          }
          break;
        case 'playing':
          this.performStateChange(PlayerState.STATE_PLAYING)
          break;
        case 'paused':
          this.performEventChange(PlayerEvent.EVENT_PAUSE)
          break;
        case 'completed':
          this.performEventChange(PlayerEvent.EVENT_COMPLETE)
          break;
        default:
          break;
      }
    });
    this.avPlayer.on('audioOutputDeviceChangeWithInfo', (data: audio.AudioStreamDeviceChangeInfo) => {
      let devicesArr = data.devices
      for (let device of devicesArr) {
        this.logger.info(`audioOutputDeviceChangeWithInfo: ${JSON.stringify(device)}`)
      }

      let reason = data.changeReason
      this.logger.info(`audioOutputDeviceChangeWithInfo reason=${audio.AudioStreamDeviceChangeReason[reason]}`)
      if (reason == 2) {
        this.pause()
      }
    })
    this.logger.info(`init success. avPlayer instance: ${this.avPlayer}`)
  }

  // https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V4/audio-playback-concurrency-0000001630145913-V4#ZH-CN_TOPIC_0000001714627429__%E7%9B%91%E5%90%AC%E9%9F%B3%E9%A2%91%E6%89%93%E6%96%AD%E4%BA%8B%E4%BB%B6
  private onAudioInterrupt(interruptEvent: audio.InterruptEvent) {
    // 在发生音频打断事件时，audioRenderer收到interruptEvent回调，此处根据其内容做相应处理
    // 先读取interruptEvent.forceType的类型，判断系统是否已强制执行相应操作
    // 再读取interruptEvent.hintType的类型，做出相应的处理
    if (interruptEvent.forceType === audio.InterruptForceType.INTERRUPT_FORCE) {
      // 强制打断类型（INTERRUPT_FORCE）：音频相关处理已由系统执行，应用需更新自身状态，做相应调整
      switch (interruptEvent.hintType) {
        case audio.InterruptHint.INTERRUPT_HINT_PAUSE:
          // 此分支表示系统已将音频流暂停（临时失去焦点），为保持状态一致，应用需切换至音频暂停状态
          // 临时失去焦点：待其他音频流释放音频焦点后，本音频流会收到resume对应的音频打断事件，到时可自行继续播放
          this.pause()
          break;
        case audio.InterruptHint.INTERRUPT_HINT_STOP:
          // 此分支表示系统已将音频流停止（永久失去焦点），为保持状态一致，应用需切换至音频暂停状态
          // 永久失去焦点：后续不会再收到任何音频打断事件，若想恢复播放，需要用户主动触发。
          this.pause()
          break;
        case audio.InterruptHint.INTERRUPT_HINT_DUCK:
          // 此分支表示系统已将音频音量降低（默认降到正常音量的20%），为保持状态一致，应用需切换至降低音量播放状态
          // 若应用不接受降低音量播放，可在此处选择其他处理方式，如主动暂停等
          break;
        case audio.InterruptHint.INTERRUPT_HINT_UNDUCK:
          // 此分支表示系统已将音频音量恢复正常，为保持状态一致，应用需切换至正常音量播放状态
          break;
        default:
          break;
      }
    } else if (interruptEvent.forceType === audio.InterruptForceType.INTERRUPT_SHARE) {
      // 共享打断类型（INTERRUPT_SHARE）：应用可自主选择执行相关操作或忽略音频打断事件
      switch (interruptEvent.hintType) {
        case audio.InterruptHint.INTERRUPT_HINT_RESUME:
          // 此分支表示临时失去焦点后被暂停的音频流此时可以继续播放，建议应用继续播放，切换至音频播放状态
          // 若应用此时不想继续播放，可以忽略此音频打断事件，不进行处理即可
          // 继续播放，此处主动执行start()，以标识符变量started记录start()的执行结果
          this.start()
          break;
        default:
          break;
      }
    }
  }

  private getNextAvailableUrl(): AudioEntry | undefined {
    let index = this.playParams?.audioEntry.findIndex((item) => item.url == this.avPlayer?.url ||
      item.fd == this.avPlayer?.fdSrc) ?? -1
    if (index >= 0 && index < (this.playParams?.audioEntry?.length ?? -1) - 1) {
      return this.playParams?.audioEntry[index + 1]
    } else {
      return undefined
    }
  }

  async play(params: PlayParams): Promise<void> {
    this.playParams = params
    try {
      await this.init() // recreate player instance
    } catch (e) {
      this.logger.error(`player init error: ${e}`)
    }
    this.setPlayAudio(params.audioEntry[0])
  }

  private setPlayAudio(audio: AudioEntry) {
    if (this.avPlayer) {
      this.audioEntry = audio
      if (audio.fd) {
        this.avPlayer.fdSrc = audio?.fd
      } else {
        this.avPlayer.url = audio?.url
      }
      this.performPlayAudioChange(audio)
    }
  }

  async pause(): Promise<void> {
    await this.avPlayer?.pause();
  }

  async start(): Promise<void> {
    if (this.getState() == PlayerState.STATE_PREPARED) {
      this.performEventChange(PlayerEvent.EVENT_START)
    }
    this.performEventChange(PlayerEvent.EVENT_PLAY)
    await this.avPlayer?.play()
  }

  async seek(position: number) {
    this.performEventChange(PlayerEvent.EVENT_SEEK_START)
    this.avPlayer?.seek(position)
  }

  async stop(): Promise<void> {
    if (this.getState() == PlayerState.STATE_STOPPED || this.getState() == PlayerState.STATE_COMPLETED ||
      this.getState() == PlayerState.STATE_ERROR) {
      this.performEventChange(PlayerEvent.EVENT_STOP)
      return
    }
    return this.avPlayer?.stop()
      .then(() => {
        this.performEventChange(PlayerEvent.EVENT_STOP)
        this.audioEntry = undefined
        this.performPlayAudioChange(undefined)
      })
  }

  async setSpeed(speed: Speed) {
    switch (speed) {
      case Speed.SPEED_0_125_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_125_X)
        break
      case Speed.SPEED_0_25_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_25_X)
        break
      case Speed.SPEED_0_50_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_50_X)
        break
      case Speed.SPEED_0_75_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_75_X)
        break
      case Speed.SPEED_1_00_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X)
        break
      case Speed.SPEED_1_25_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_25_X)
        break
      case Speed.SPEED_1_50_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_50_X)
        break
      case Speed.SPEED_1_75_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_75_X)
        break
      case Speed.SPEED_2_00_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_2_00_X)
        break
      case Speed.SPEED_3_00_X:
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_3_00_X)
        break
    }
  }

  getPosition(): number {
    return this.avPlayer?.currentTime ?? -1
  }

  getDuration(): number {
    return this.avPlayer?.duration ?? -1
  }

  getAudioEntity(): AudioEntry | undefined {
    return this.audioEntry
  }

  getPlayParams(): PlayParams | undefined {
    return this.playParams
  }

  performEventChange(event: PlayerEvent): void {
    super.performEventChange(event)
    switch (event) {
      case PlayerEvent.EVENT_INIT_START:
        this.performStateChange(PlayerState.STATE_INITIALIZING);
        break
      case PlayerEvent.EVENT_INIT_DONE:
        this.performStateChange(PlayerState.STATE_INITIALIZED);
        break
      case PlayerEvent.EVENT_PREPARE_START:
        this.performStateChange(PlayerState.STATE_PREPARING);
        break
      case PlayerEvent.EVENT_PREPARE_DONE:
        this.performStateChange(PlayerState.STATE_PREPARED);
        break
      case PlayerEvent.EVENT_PAUSE:
        this.performStateChange(PlayerState.STATE_PAUSED);
        break
      case PlayerEvent.EVENT_SEEK_START:
        this.performStateChange(PlayerState.STATE_SEEKING);
        break
      case PlayerEvent.EVENT_SEEK_DONE:
        if (this.avPlayer?.state == "prepared") {
          this.performStateChange(PlayerState.STATE_PREPARED);
        } else if (this.avPlayer?.state == "playing") {
          this.performStateChange(PlayerState.STATE_PLAYING);
        } else {
          this.performStateChange(PlayerState.STATE_PAUSED);
        }
        break
      case PlayerEvent.EVENT_BUFFER_START:
        this.performStateChange(PlayerState.STATE_BUFFERING);
        break
      case PlayerEvent.EVENT_BUFFER_DONE:
        this.performStateChange(PlayerState.STATE_PLAYING);
        break
      case PlayerEvent.EVENT_STOP:
        this.performStateChange(PlayerState.STATE_STOPPED);
        break
      case PlayerEvent.EVENT_ERROR:
        this.performStateChange(PlayerState.STATE_ERROR);
        break
      case PlayerEvent.EVENT_COMPLETE:
        this.performStateChange(PlayerState.STATE_COMPLETED);
        break
      case PlayerEvent.EVENT_RELEASE:
        this.performStateChange(PlayerState.STATE_IDLE);
        break
    }
  }

  async release(): Promise<void> {
    await this.avPlayer?.release()
    this.audioEntry = undefined
    this.avPlayer = undefined
    this.playParams = undefined
    this.performEventChange(PlayerEvent.EVENT_RELEASE)
    super.release()
  }
}
