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
import { avSession } from '@kit.AVSessionKit';
import { JSON } from '@kit.ArkTS';
import { SXBaseAudioPlayer } from './SXBaseAudioPlayer';
import { bundleManager } from '@kit.AbilityKit';
import { LogUtil } from './helper/LogUtil';

const DEFAULT_POSITION_INTERVAL: number = 1000

/**
 * 跨设备投播播放器
 */
export class SXCastPlayer extends SXBaseAudioPlayer {
  private castController: avSession.AVCastController
  private avCastPlayerState: avSession.PlaybackState = avSession.PlaybackState.PLAYBACK_STATE_IDLE
  private playItem: avSession.AVQueueItem | null = null
  private lastUpdateTime: number = 0
  private position: number = 0
  private duration: number = 0
  private playParams?: PlayParams
  private audioEntry?: AudioEntry
  private appName?: string
  private logger: LogUtil

  constructor(controller: avSession.AVCastController, enableLog: boolean) {
    super()
    this.castController = controller
    this.logger = new LogUtil(enableLog, "SXCastPlayer")
  }

  private async init(): Promise<void> {
    this.logger.info('init start')
    this.performEventChange(PlayerEvent.EVENT_INIT_START)
    if (this.castController == null) {
      this.performEventChange(PlayerEvent.EVENT_ERROR)
      return
    }
    this.performEventChange(PlayerEvent.EVENT_INIT_DONE)
    this.castController ?.sendControlCommand({
      command: 'setLoopMode',
      parameter: avSession.LoopMode.LOOP_MODE_SEQUENCE,
    });
    this.castController.on('seekDone', (position: number) => {
      this.performPositionUpdate(position)
      this.performEventChange(PlayerEvent.EVENT_SEEK_DONE)
    });
    this.castController.on('error', (error: BusinessError) => {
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
    this.castController.on('playbackStateChange', 'all', async (avState: avSession.AVPlaybackState) => {
      if (avState.position) {
        this.onCastPositionUpdate(avState.position.elapsedTime)
      }
      const duration = avState.extras?.['duration']
      if (duration) {
        this.onCastDurationUpdate(duration as number)
      }
      if (avState.state) {
        this.onCastStateUpdate(avState.state)
      }
    });
    try {
      let bundleInfo =
        await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
      this.appName = bundleInfo.name
    } catch (e) {
      this.logger.warn(`filed to get bundleInfo.name. error:${e}`)
    }
    this.logger.info('init success')
  }

  private async onCastStateUpdate(state: avSession.PlaybackState) {
    this.logger.debug(`onCastStateUpdate-> state: ${avSession.PlaybackState[state]}`)
    if (this.avCastPlayerState == state) {
      return
    }
    this.avCastPlayerState = state
    switch (this.avCastPlayerState) {
      case avSession.PlaybackState.PLAYBACK_STATE_IDLE:
        this.performStateChange(PlayerState.STATE_STOPPED)
        break;
      case avSession.PlaybackState.PLAYBACK_STATE_INITIAL:
        this.performEventChange(PlayerEvent.EVENT_PREPARE_START)
        break;
      case avSession.PlaybackState.PLAYBACK_STATE_PREPARE:
        this.performEventChange(PlayerEvent.EVENT_PREPARE_DONE)
        if (this.playParams?.startPosition && this.getDuration() - this.playParams!.startPosition > 10 * 1000) {
          await this.seek(this.playParams?.startPosition)
        }
        if (this.playParams?.playSpeed) {
          this.setSpeed(this.playParams?.playSpeed)
        }
        if (this.playParams?.playWhenPrepared != false) {
          await this.castController?.start(this.playItem)
        }
        break;
      case avSession.PlaybackState.PLAYBACK_STATE_PLAY:
        this.performStateChange(PlayerState.STATE_PLAYING)
        break;
      case avSession.PlaybackState.PLAYBACK_STATE_PAUSE:
        this.performEventChange(PlayerEvent.EVENT_PAUSE)
        break;
      case avSession.PlaybackState.PLAYBACK_STATE_COMPLETED:
        this.performEventChange(PlayerEvent.EVENT_COMPLETE)
        break;
      default:
        break;
    }
  }

  private onCastPositionUpdate(time: number) {
    this.logger.debug(`onCastPositionUpdate-> time: ${time}`)
    this.position = time
    if (this.lastUpdateTime == 0) {
      this.performPositionUpdate(time)
      this.lastUpdateTime = time
    } else if (Math.abs(time - this.lastUpdateTime) >= DEFAULT_POSITION_INTERVAL) {
      this.performPositionUpdate(time)
      this.lastUpdateTime = time
    } else if (time == this.duration) {
      this.performPositionUpdate(time)
      this.lastUpdateTime = time
    }
  }

  private onCastDurationUpdate(duration: number) {
    this.logger.debug(`onCastDurationUpdate-> duration: ${duration}`)
    if (this.duration != duration) {
      this.duration = duration
      this.performDurationChange(duration)
    }
  }

  private getNextAvailableUrl(): AudioEntry | undefined {
    let index = this.playParams?.audioEntry.findIndex((item) => item.url == this.playItem?.description?.mediaUri ||
      item.fd == this.playItem?.description?.fdSrc) ?? -1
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
      this.logger.error(`cast player init error: ${JSON.stringify(e)}`)
      this.performError(e)
      return
    }

    this.setPlayAudio(params.audioEntry[0])
  }

  private setPlayAudio(audio: AudioEntry) {
    this.logger.info(`cast player play: ${JSON.stringify(audio)}`)
    this.audioEntry = audio
    this.startCast(audio)
    this.performPlayAudioChange(audio)
  }

  private async startCast(entry: AudioEntry) {
    const metaData = this.playParams?.metaData
    if (!metaData) {
      this.logger.error(`cast player: metaData is undefinded`)
      this.performError({
        code: 52423,
        name: "metaData in undefined",
        message: "metaData in undefined"
      })
      return
    }
    let downloadFd: media.AVFileDescriptor | undefined = undefined
    let url: string | undefined = undefined
    if (entry.fd) {
      downloadFd = entry.fd
      url = undefined
    } else {
      downloadFd = undefined
      url = entry.url
    }
    this.playItem = {
      itemId: this.stringToHashCode(metaData.assetId),
      description: {
        assetId: metaData.assetId,
        title: metaData.subtitle,
        artist: metaData.artist,
        mediaUri: url,
        fdSrc: downloadFd,
        mediaType: 'AUDIO',
        startPosition: this.playParams?.startPosition ?? 0,
        duration: metaData.duration,
        mediaImage: metaData.mediaImage,
        albumTitle: metaData.title,
        appName: this.appName,
      }
    }
    this.logger.info(`cast player play: ${JSON.stringify(this.playItem)}`)
    this.castController.prepare(this.playItem)
  }

  private stringToHashCode(str: string): number {
    let hash = 0
    for (let i = 0; i < str.length; i++) {
      const char = str.charCodeAt(i)
      hash = ((hash << 5) - hash) + char
      hash = hash & hash // Convert to 32-bit integer
    }
    return Math.abs(hash)
  }

  async pause(): Promise<void> {
    await this.castController?.sendControlCommand({
      command: 'pause',
    });
  }

  async start(): Promise<void> {
    if (this.getState() == PlayerState.STATE_PREPARED) {
      this.performEventChange(PlayerEvent.EVENT_START)
    }
    this.performEventChange(PlayerEvent.EVENT_PLAY)
    await this.castController ?.sendControlCommand({
      command: 'play'
    });
  }

  async seek(position: number) {
    this.performEventChange(PlayerEvent.EVENT_SEEK_START)
    await this.castController ?.sendControlCommand({
      command: 'seek',
      parameter: position,
    });
  }

  async stop(): Promise<void> {
    if (this.getState() == PlayerState.STATE_STOPPED || this.getState() == PlayerState.STATE_COMPLETED ||
      this.getState() == PlayerState.STATE_ERROR) {
      this.performEventChange(PlayerEvent.EVENT_STOP)
      return
    }
    return this.castController ?.sendControlCommand({
      command: 'stop'
    })
      .then(() => {
        this.performEventChange(PlayerEvent.EVENT_STOP)
        this.audioEntry = undefined
        this.performPlayAudioChange(undefined)
      })
  }

  getPosition(): number {
    return this.position
  }

  async setSpeed(speed: Speed) {
    this.logger.debug(`cast player setSpeed: ${Speed[speed]}`)
    switch (speed) {
      case Speed.SPEED_0_125_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_125_X)
        break
      case Speed.SPEED_0_25_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_25_X)
        break
      case Speed.SPEED_0_50_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_50_X)
        break
      case Speed.SPEED_0_75_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_75_X)
        break
      case Speed.SPEED_1_00_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X)
        break
      case Speed.SPEED_1_25_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_25_X)
        break
      case Speed.SPEED_1_50_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_50_X)
        break
      case Speed.SPEED_1_75_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_75_X)
        break
      case Speed.SPEED_2_00_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_2_00_X)
        break
      case Speed.SPEED_3_00_X:
        this.innerSetSpeed(media.PlaybackSpeed.SPEED_FORWARD_3_00_X)
        break
    }
  }

  private async innerSetSpeed(speed: media.PlaybackSpeed) {
    return this.castController ?.sendControlCommand({
      command: 'setSpeed',
      parameter: speed,
    });
  }

  getDuration(): number {
    return this.duration ?? -1
  }

  getAudioEntity(): AudioEntry | undefined {
    return this.audioEntry
  }

  getPlayParams(): PlayParams | undefined {
    return this.playParams
  }

  performEventChange(event: PlayerEvent): void {
    this.logger.debug(`cast player performEventChange: ${PlayerEvent[event]}`)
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
        if (this.avCastPlayerState == avSession.PlaybackState.PLAYBACK_STATE_PREPARE) {
          this.performStateChange(PlayerState.STATE_PREPARED);
        } else if (this.avCastPlayerState == avSession.PlaybackState.PLAYBACK_STATE_PLAY) {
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
    this.castController?.off('seekDone')
    this.castController?.off('error')
    this.castController?.off('playbackStateChange')
    await this.castController?.release()
    this.performEventChange(PlayerEvent.EVENT_RELEASE)
    this.playParams = undefined
    super.release()
    this.logger.info(`cast player released`)
  }
}