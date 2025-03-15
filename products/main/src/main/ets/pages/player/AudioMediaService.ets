/*
 * Copyright (c) 2023 Huawei Device Co., Ltd.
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

import { media } from '@kit.MediaKit';
import { common, wantAgent } from '@kit.AbilityKit';
import { avSession } from '@kit.AVSessionKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LogUtil } from '@pura/harmony-utils';
import { AudioParam } from '../../viewmodel/common/AudioParam';
import { MediaTools } from './MediaTools';
import Constants from '../../constants/Constants';
import { BackgroundUtil } from './BackgroundUtil';

const TAG = 'MediaService';

export enum AudioPlayerState {
  IDLE,
  INITIALIZED,
  LOAD,
  PREPARED,
  PLAY,
  PAUSE,
  STOP,
  ERROR,
  COMPLETED,
  RELEASED,
  PROGRESS_SPEED,
  TIME_UPDATE,
  VOLUME_CHANGE,
  UNKNOWN
}

export enum MusicPlayMode {
  SINGLE_CYCLE = 0,
  ORDER = 1,
  RANDOM = 2
}

export class AudioMediaService {
  
  private context: common.UIAbilityContext | undefined = AppStorage.get('context');
  public avPlayer?: media.AVPlayer;
  private session?: avSession.AVSession;
  private songItem: AudioParam = new AudioParam(); // 当前正在播放的音乐
  private playMode: MusicPlayMode = MusicPlayMode.ORDER;
  private state: AudioPlayerState = AudioPlayerState.IDLE;
  private isFirst: boolean = true;
  private isPrepared: boolean = false;
  private musicIndex: number = 0;
  private songList: AudioParam[] = [];
  private isCurrent: boolean = true;

  private seekCall: (seekDoneTime: number) => void = (seekDoneTime: number) => {
    this.isCurrent = true;
    LogUtil.info(TAG, `AVPlayer seek succeeded, seek time is ${seekDoneTime}`);
    this.setPlayState({
      position: {
        elapsedTime: this.getCurrentTime(),
        updateTime: new Date().getTime()
      }
    });
  };
  private errorCall: (err: BusinessError) => void = (err: BusinessError) => {
    LogUtil.error(TAG, `Invoke avPlayer failed, code is ${err.code}, message is ${err.message}`);
    this.avPlayer?.reset();
  };
  private updateTimeCall: (updateTime: number) => void = (updateTime: number) => {
    if (this.isCurrent) {
      AppStorage.setOrCreate(Constants.SL_AUDIO_CURRENT_TIME, MediaTools.msToCountdownTime(updateTime));
      AppStorage.setOrCreate<number>(Constants.SL_AUDIO_PROGRESS, updateTime);
    }
  };
  private updateDurationCall: (duration: number) => void = (duration: number) => {
    AppStorage.setOrCreate(Constants.SL_AUDIO_TOTAL_TIME, MediaTools.msToCountdownTime(duration));
    AppStorage.setOrCreate<number>(Constants.SL_AUDIO_PROGRESS_MAX, duration);
  };
  private stateCall: (state: string) => Promise<void> = async (state: string) => {
    switch (state) {
      case 'idle':
        LogUtil.info(TAG, 'AVPlayer state idle called.');
        this.state = AudioPlayerState.IDLE;
        this.songItem = this.songList[this.musicIndex];
        let url = this.songItem.audioUrl;
        if (this.avPlayer && url) {
          this.avPlayer.url = url;
          LogUtil.info(TAG, 'loadAsset avPlayer.url:' + this.avPlayer.fdSrc);
        }
        break;
      case 'initialized':
        LogUtil.info(TAG, 'AVPlayer state initialized called.');
        this.state = AudioPlayerState.INITIALIZED;
        if (this.avPlayer) {
          this.avPlayer.prepare().then(() => {
            LogUtil.info(TAG, 'AVPlayer prepare succeeded.');
          }, (err: BusinessError) => {
            LogUtil.error(TAG, `Invoke prepare failed, code is ${err.code}, message is ${err.message}`);
          });
        }
        break;
      case 'prepared':
        LogUtil.info(TAG, 'AVPlayer state prepared called.');
        this.state = AudioPlayerState.PREPARED;
        this.isPrepared = true;
        AppStorage.setOrCreate('totalTime', MediaTools.msToCountdownTime(this.getDuration()));
        AppStorage.setOrCreate('progressMax', this.getDuration());
        if (this.avPlayer) {
          this.avPlayer.play();
        }
        this.setAVMetadata();
        LogUtil.info(TAG, 'AVPlayer prepared succeeded.');
        break;
      case 'playing':
        LogUtil.info(TAG, 'AVPlayer state playing called.');
        this.state = AudioPlayerState.PLAY;
        break;
      case 'paused':
        LogUtil.info(TAG, 'AVPlayer state paused called.');
        this.state = AudioPlayerState.PAUSE;
        break;
      case 'completed':
        LogUtil.info(TAG, 'AVPlayer state completed called.');
        this.state = AudioPlayerState.COMPLETED;
        this.playNextAuto(false);
        break;
      case 'stopped':
        LogUtil.info(TAG, 'AVPlayer state stopped called.');
        this.state = AudioPlayerState.STOP;
        if (this.avPlayer) {
          this.avPlayer.reset();
        }
        break;
      case 'released':
        LogUtil.info(TAG, 'AVPlayer state released called.');
        this.state = AudioPlayerState.RELEASED;
        break;
      default:
        LogUtil.info(TAG, 'AVPlayer state unknown called.');
        this.state = AudioPlayerState.UNKNOWN;
        break;
    }
    this.updateIsPlay(this.state === AudioPlayerState.PLAY);
    this.updateNeedShow(this.state !== AudioPlayerState.IDLE && this.state !== AudioPlayerState.RELEASED);
  };
  private playCall: () =>void = () => {
    LogUtil.info(TAG, `on play , do play task`);
    if (this.isFirst) {
      this.loadAssent(0);
    } else {
      this.play();
    }
  };
  private pauseCall: () =>void = () => {
    LogUtil.info(TAG, `on pause , do pause task`);
    this.pause();
  };
  private playNextCall: () =>void = () => {
    LogUtil.info(TAG, `on playNext , do playNext task`);
    this.playNextAuto(true);
  };
  private playPreviousCall: () =>void = () => {
    LogUtil.info(TAG, `on playPrevious , do playPrevious task`);
    this.playPrevious();
  };

  constructor() {
    // let list: AudioParam[] | undefined = AppStorage.get(Constants.SL_AUDIO_PARAM_LIST);
    // let index: number | undefined = AppStorage.get(Constants.SL_AUDIO_LIST_INDEX);
    // if (list) {
    //   this.songList = list;
    //   this.musicIndex = index || 0;
    // }
    this.initAudioPlayer();
  }

  public static getInstance(): AudioMediaService {
    let mediaService: AudioMediaService | undefined = AppStorage.get(Constants.audioMediaService);
    if (!mediaService) {
      mediaService = new AudioMediaService();
      AppStorage.setOrCreate(Constants.audioMediaService, mediaService);
    }
    return mediaService;
  }

  private initAudioPlayer() {
    media.createAVPlayer().then(async avPlayer => {
      if (avPlayer !== null) {
        this.avPlayer = avPlayer;
        this.setAVPlayerCallback();
        this.createSession();
      }
    }) .catch((error: BusinessError) => {
      LogUtil.error(TAG, 'this avPlayer: ', `catch error happened,error code is ${error.code}`)
    })
  }

  private setAVPlayerCallback() {
    if (!this.avPlayer) {
      return;
    }
    this.avPlayer.on('seekDone', this.seekCall);

    this.avPlayer.on('error', this.errorCall);

    this.avPlayer.on('timeUpdate', this.updateTimeCall);

    this.avPlayer.on('durationUpdate', this.updateDurationCall);

    this.avPlayer.on('stateChange', this.stateCall)
  }

  async createSession() {
    if (!this.context) {
      return;
    }
    this.session = await avSession.createAVSession(this.context, 'SESSION_NAME', 'audio');
    this.session.activate();
    LogUtil.info(TAG, `session create done : sessionId : ${this.session.sessionId}`);
    this.setAVMetadata();
    let wantAgentInfo: wantAgent.WantAgentInfo = {
      wants: [
        {
          bundleName: this.context.abilityInfo.bundleName,
          abilityName: this.context.abilityInfo.name
        }
      ],
      operationType: wantAgent.OperationType.START_ABILITIES,
      requestCode: 0,
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
    }
    wantAgent.getWantAgent(wantAgentInfo).then((agent) => {
      if (this.session) {
        this.session.setLaunchAbility(agent);
      }
    })
    this.setListenerForMesFromController();
  }

  async setListenerForMesFromController() {
    if (!this.session) {
      return;
    }
    this.session.on('play', this.playCall);
    this.session.on('pause', this.pauseCall);
    this.session.on('playNext', this.playNextCall);
    this.session.on('playPrevious', this.playPreviousCall);
  }

  async unregisterSessionListener() {
    if (!this.session) {
      return;
    }
    this.session.off('play');
    this.session.off('pause');
    this.session.off('playNext');
    this.session.off('playPrevious');
  }

  async setAVMetadata() {
    let id = this.musicIndex;
    try {
      if (this.context) {
        let mediaImage = this.songList[this.musicIndex].coverUrl ;
        LogUtil.info(TAG, 'getPixelMapFromResource success' + JSON.stringify(mediaImage));
        let metadata: avSession.AVMetadata = {
          assetId: `${id}`,
          title: this.songList[this.musicIndex].title,
          artist: this.songList[this.musicIndex].artist,
          mediaImage: mediaImage,
          duration: this.getDuration()
        };
        if (this.session) {
          this.session.setAVMetadata(metadata).then(() => {
            LogUtil.info(TAG, 'SetAVMetadata successfully');
          }).catch((err: BusinessError) => {
            LogUtil.error(TAG, `SetAVMetadata BusinessError: code: ${err.code}, message: ${err.message}`);
          });
        }
      }
    } catch (error) {
      LogUtil.error(TAG, `SetAVMetadata try: code: ${(error as BusinessError).code},
       message: ${(error as BusinessError).message}`);
    }
  }

  /**
   * Play music by index.
   *
   * @param musicIndex
   */
  async loadAssent(musicIndex: number = this.musicIndex) {
    if (musicIndex >= this.songList.length) {
      LogUtil.error(TAG, `current musicIndex ${musicIndex}`);
      return;
    }
    if (this.musicIndex !== musicIndex) {
      AppStorage.set(Constants.SL_AUDIO_LIST_INDEX, musicIndex);
    }
    BackgroundUtil.startContinuousTask(this.context);
    this.updateMusicIndex(musicIndex);
    if (this.isFirst && this.avPlayer) {
      this.isFirst = false;
      this.songItem = this.songList[this.musicIndex];
      let url = this.songItem.audioUrl;
      if (url) {
        this.avPlayer.url = url;
        LogUtil.info(TAG, 'loadAsset avPlayer.url:' + this.avPlayer.fdSrc);
      }
    } else {
      await this.stop();
    }
  }

  /**
   * Get whether the music is played for the first.
   *
   * @returns isFirst
   */
  public getFirst() {
    return this.isFirst;
  }

  /**
   * Set music play mode.
   *
   * @param playMode
   */
  public setPlayModel(playMode: MusicPlayMode) {
    this.playMode = playMode;
    LogUtil.info(TAG, 'setPlayModel mode: ' + this.playMode);
  }

  /**
   * Get music play mode.
   *
   * @returns playMode.
   */
  public getPlayMode() {
    return this.playMode;
  }

  private updateIsPlay(isPlay: boolean) {
    AppStorage.setOrCreate<boolean>(Constants.SL_AUDIO_PLAYING, isPlay);
    this.setPlayState({
      state: isPlay ? avSession.PlaybackState.PLAYBACK_STATE_PLAY : avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
      position: {
        elapsedTime: this.getCurrentTime(),
        updateTime: new Date().getTime()
      }
    });
  }

  private updateNeedShow(isNeedShow: boolean) {
    AppStorage.setOrCreate<boolean>(Constants.SL_AUDIO_NEED_SHOW, isNeedShow);
  }

  /**
   * Seek play music.
   *
   * @param ms.
   */
  public seek(ms: number) {
    if (this.isPrepared && this.state != AudioPlayerState.ERROR && this.avPlayer) {
      let seekMode = this.getCurrentTime() < ms ? 0 : 1;
      let realTime = (ms <= 0 ? 0 : (ms >= this.getDuration() ? this.getDuration() : ms));
      this.isCurrent = false;
      this.avPlayer.seek(realTime, seekMode);
    }
  }

  public getCurrentTime() {
    if (this.isPrepared && this.avPlayer) {
      return this.avPlayer.currentTime;
    }
    return 0;
  }

  public getDuration() {
    if (this.isPrepared && this.avPlayer) {
      return this.avPlayer.duration;
    }
    return 0;
  }

  private start(seekMs?: number) {
    LogUtil.info(TAG, 'AVPlayer play() isPrepared:' + this.isPrepared + ', state:' + this.state + '，seek:' + seekMs);
    if (this.avPlayer) {
      this.avPlayer.prepare().then(() => {
      }).catch((error: BusinessError) => {
        LogUtil.error(TAG, `start error ${JSON.stringify(error)}`)
        this.state = AudioPlayerState.ERROR;
        this.updateIsPlay(false);
        this.isPrepared = false;
      });
    }
  }

  /**
   * Play music.
   */
  public async play() {
    LogUtil.info(TAG, 'AVPlayer play() isPrepared:' + this.isPrepared + ', state:' + this.state);
    BackgroundUtil.startContinuousTask(this.context);
    if (!this.isPrepared) {
      this.start(0);
    } else if (this.avPlayer) {
      this.avPlayer.play().then(() => {
        LogUtil.info(TAG, 'progressTime play() current time:' + this.getCurrentTime());
        this.seek(this.getCurrentTime());
        this.updateIsPlay(true);
        this.state = AudioPlayerState.PLAY;
      })
    }
  }

  /**
   * Pause music.
   */
  public pause() {
    LogUtil.info(TAG, 'AVPlayer pause() isPrepared:' + this.isPrepared + ', state:' + this.state);
    if (this.isPrepared && this.state === AudioPlayerState.PLAY && this.avPlayer) {
      this.avPlayer.pause().then(() => {
        this.state = AudioPlayerState.PAUSE;
        this.updateIsPlay(false);
      });
    }
  }

  /**
   * Play next music.
   *
   * @param isFromControl
   */
  public playNextAuto(isFromControl: boolean) {
    LogUtil.info(TAG, 'playNextAuto mode:' + this.playMode);
    switch (this.playMode) {
      case MusicPlayMode.SINGLE_CYCLE:
        if (isFromControl) {
          this.playNext();
        } else if (this.avPlayer) {
          this.avPlayer.play();
        }
        break;
      case MusicPlayMode.ORDER:
        this.playNext();
        break;
      case MusicPlayMode.RANDOM:
        this.playRandom();
        break;
      default:
        break;
    }
  }

  private playNext() {
    LogUtil.info(TAG, 'playNext Index:' + this.musicIndex + ', length-1:' + (this.songList.length - 1));
    if (this.musicIndex === this.songList.length - 1) {
      this.loadAssent(0);
    } else {
      this.loadAssent(this.musicIndex + 1);
    }
  }

  /**
   * Play previous music.
   */
  public playPrevious() {
    switch (this.playMode) {
      case MusicPlayMode.RANDOM:
        this.playRandom();
        break;
      case MusicPlayMode.ORDER:
      case MusicPlayMode.SINGLE_CYCLE:
        if (this.musicIndex === 0) {
          this.updateMusicIndex(this.songList.length - 1);
        } else {
          this.updateMusicIndex(this.musicIndex - 1);
        }
        LogUtil.info(TAG, 'setLastIndex:' + this.musicIndex);
        this.loadAssent(this.musicIndex);
        break;
      default:
        break;
    }
  }

  private playRandom() {
    let num = Math.round(Math.random() * (this.songList.length - 1));
    if (this.musicIndex === num) {
      this.playRandom();
    } else {
      this.updateMusicIndex(num);
      this.loadAssent(num);
    }
    LogUtil.info(TAG, 'play Random:' + this.musicIndex);
  }

  /**
   * Stop music
   */
  public async stop() {
    LogUtil.info(TAG, 'stop()');
    if (this.isPrepared && this.avPlayer) {
      await this.avPlayer.stop();
      this.updateIsPlay(false);
      this.state = AudioPlayerState.PAUSE;
    }
  }

  private async reset() {
    LogUtil.info(TAG, 'reset()');
    if (this.avPlayer) {
      await this.avPlayer.reset();
    }
    this.isPrepared = false;
  }

  changeResource() {
    this.updateIsPlay(false);
    this.stop();
    this.reset();
    let list: AudioParam[] | undefined = AppStorage.get(Constants.SL_AUDIO_PARAM_LIST);
    let index: number | undefined = AppStorage.get(Constants.SL_AUDIO_LIST_INDEX);
    this.songList = list || [];
    this.musicIndex = index || 0;
    this.isFirst = true;
  }

  /**
   * release avPlayer.
   */
  public release() {
    if (this.avPlayer && this.session && this.context) {
      this.updateIsPlay(false);
      this.stop();
      this.reset();
      this.avPlayer.release();
      this.state = AudioPlayerState.IDLE;
      BackgroundUtil.stopContinuousTask(this.context);
      this.unregisterSessionListener();
      this.session.destroy((err: BusinessError) => {
        if (err) {
          LogUtil.error(TAG, `Failed to destroy session. Code: ${err.code}, message: ${err.message}`);
        } else {
          LogUtil.info(TAG, `Destroy : SUCCESS `);
        }
      });
    }
  }

  private updateMusicIndex(musicIndex: number) {
    LogUtil.info(TAG, 'updateMusicIndex ===> ' + musicIndex);
    AppStorage.setOrCreate('selectIndex', musicIndex);
    if (this.musicIndex !== musicIndex) {
      this.musicIndex = musicIndex;
    }
    LogUtil.info(TAG, 'this.session !== undefined ===> ' + (this.session != undefined));
    if (this.session !== undefined) {
      this.setAVMetadata();
    }
  }

  private async setPlayState(playbackState: avSession.AVPlaybackState) {
    if (this.session) {
      this.session.setAVPlaybackState(playbackState, (err: BusinessError) => {
        if (err) {
          LogUtil.info(TAG, `SetAVPlaybackState BusinessError: code: ${err.code}, message: ${err.message}`);
        } else {
          LogUtil.info(TAG, 'SetAVPlaybackState successfully');
        }
      });
    }
  }
}