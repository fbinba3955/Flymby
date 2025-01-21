import { avSession } from '@kit.AVSessionKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Context, wantAgent } from '@kit.AbilityKit';
import { AppUtil, LogUtil } from '@pura/harmony-utils';

const TAG: string = 'AvManager - '

export interface AvSessionCallback {
  onSuccess: (type?: string) => void,
  onError: (error: BusinessError | string) => void
}

export interface AvSessionListener {
  sessionPlayCallback: () => void;
  sessionPauseCallback: () => void;
  sessionStopCallback: () => void;
  sessionPlayNextCallback: () => void;
  sessionPlayPreviousCallback: () => void;
  sessionFastForwardCallback: (time?: number) => void;
  sessionRewindCallback: (time?: number) => void;
  sessionSeekCallback: (seekTime: number) => void;
}

export class AvManager {
  mCurrentAVSession?: avSession.AVSession
  mAvSessionListener?: AvSessionListener
  mSessionId: string | undefined = undefined
  mRegisterFinished: boolean = false
  mCurrentPlayState: number = 0

  // 设置播控中心监听器
  setAvSessionListener(listener: AvSessionListener) {
    this.mAvSessionListener = listener;
  }

  // 创建媒体数据
  createMetadata(
    id: string,
    title: string,
    duration: number,
    imageUrl: string
  ): avSession.AVMetadata {
    let metadata: avSession.AVMetadata = {
      assetId: id,
      title: title,
      mediaImage: imageUrl,
      duration: duration
    }
    return metadata;
  }

  // 创建播控中心会话
  createAvSession(
    context: Context,
    tag: string,
    type: avSession.AVSessionType = "video",
    metadata: avSession.AVMetadata, callback: AvSessionCallback) {
    // 如果session已经存在
    if (this.mCurrentAVSession && this.mSessionId) {
      this.mCurrentAVSession.setAVMetadata(metadata).then(() => {
        LogUtil.info(TAG, 'SetAVMetadata successfully');
        callback.onSuccess('refresh');
      }).catch((err: BusinessError) => {
        LogUtil.error(TAG, `SetAVMetadata BusinessError: code: ${err.code}, message: ${err.message}`);
        callback.onError(err);
      });
    } else {
      avSession.createAVSession(context, tag, type).then((data: avSession.AVSession) => {
        this.mCurrentAVSession = data;
        this.mSessionId = this.mCurrentAVSession.sessionId;
        LogUtil.info(TAG, `CreateAVSession : SUCCESS : sessionId = ${this.mSessionId}`)
        this.setLaunchAbility();
        this.mCurrentAVSession.setAVMetadata(metadata).then(() => {
          LogUtil.info(TAG, 'SetAVMetadata successfully');
          this.mCurrentAVSession?.activate().then(() => {
            LogUtil.info(TAG, 'Activate successfully');
            this.mRegisterFinished = true;
            callback.onSuccess('init');
          });
        }).catch((err: BusinessError) => {
          LogUtil.error(TAG, `SetAVMetadata BusinessError: code: ${err.code}, message: ${err.message}`);
          callback.onError(err);
        });
      }).catch((err: BusinessError) => {
        LogUtil.error(TAG, `CreateAVSession BusinessError: code: ${err.code}, message: ${err.message}`)
        callback.onError(err);
      });
    }
  }

  // 设置拉起的Ability
  private setLaunchAbility() {
    const wantAgentInfo: wantAgent.WantAgentInfo = {
      wants: [
        {
          bundleName: AppUtil.getContext().abilityInfo.bundleName, // 待启动Ability所在的应用Bundle名称
          abilityName: AppUtil.getContext().abilityInfo.name // 待启动Ability名称
        }
      ],
      operationType: wantAgent.OperationType.START_ABILITIES, // 动作类型，START_ABILITY 表示开启多个有页面的Ability
      requestCode: 0, // 使用者定义的一个私有值
      wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG] // 动作执行属性，UPDATE_PRESENT_FLAG 表示使用新的WantAgent的额外数据替换已存在的WantAgent中的额外数据
    };
    wantAgent.getWantAgent(wantAgentInfo).then((agent) => {
      if (this.mCurrentAVSession) {
        this.mCurrentAVSession.setLaunchAbility(agent);
      }
    });
  }

  // 播控中心监听器
  public async initAvSessionListener(action?: string[]) {
    if (!this.mCurrentAVSession) {
      return;
    }
    let _actions = !action || action.length === 0 ?
      ['play', 'pause', 'stop', 'playNext', 'playPrevious', 'fastForward', 'rewind', 'seek'] : action
    if (_actions.indexOf('play') >= 0) {
      this.mCurrentAVSession.on('play', () => this.mAvSessionListener?.sessionPlayCallback()); // 设置播放命令监听事件
    }
    if (_actions.indexOf('pause') >= 0) {
      this.mCurrentAVSession.on('pause', () => this.mAvSessionListener?.sessionPauseCallback()); // 设置暂停命令监听事件
    }
    if (_actions.indexOf('stop') >= 0) {
      this.mCurrentAVSession.on('stop', () => this.mAvSessionListener?.sessionStopCallback()); // 设置停止命令监听事件
    }
    if (_actions.indexOf('playNext') >= 0) {
      this.mCurrentAVSession.on('playNext', () => this.mAvSessionListener?.sessionStopCallback()); // 设置播放下一个监听事件
    }
    if (_actions.indexOf('playPrevious') >= 0) {
      this.mCurrentAVSession.on('playPrevious', () => this.mAvSessionListener?.sessionStopCallback()); // 设置播放上一个监听事件
    }
    if (_actions.indexOf('fastForward') >= 0) {
      this.mCurrentAVSession.on('fastForward',
        (time?: number) => this.mAvSessionListener?.sessionFastForwardCallback(time)); // 设置快进命令监听事件
    }
    if (_actions.indexOf('rewind') >= 0) {
      this.mCurrentAVSession.on('rewind',
        (time?: number) => this.mAvSessionListener?.sessionRewindCallback(time)); // 设置快退命令监听事件
    }
    if (_actions.indexOf('seek') >= 0) {
      this.mCurrentAVSession.on('seek',
        (seekTime: number) => this.mAvSessionListener?.sessionSeekCallback(seekTime)); // 设置跳转节点监听事件
    }
  }

  // 取消播控中心的监听器
  public async removeAvSessionListener() {
    if (!this.mCurrentAVSession) {
      return;
    }
    this.mCurrentAVSession.off('play');
    this.mCurrentAVSession.off('pause');
    this.mCurrentAVSession.off('stop');
    this.mCurrentAVSession.off('playNext');
    this.mCurrentAVSession.off('playPrevious');
    this.mCurrentAVSession.off('fastForward');
    this.mCurrentAVSession.off('rewind');
    this.mCurrentAVSession.off('seek');
  }

  // 上报状态到播控中心
  public report(type: string, data: Record<string, Object>) {
    if (this.mRegisterFinished === false) {
      return;
    }
    switch (type) {
      case 'play':
        LogUtil.info(TAG, `Report : type = play, data = ${JSON.stringify(data)}`);
        this.mCurrentPlayState = avSession.PlaybackState.PLAYBACK_STATE_PLAY
        this.setAvSessionPlayState({
          state: avSession.PlaybackState.PLAYBACK_STATE_PLAY,
        });
        break;
      case 'init':
        this.mCurrentPlayState = avSession.PlaybackState.PLAYBACK_STATE_INITIAL
        this.setAvSessionPlayState({
          state: avSession.PlaybackState.PLAYBACK_STATE_INITIAL,
        });
        break;
      case 'prepare':
        this.mCurrentPlayState = avSession.PlaybackState.PLAYBACK_STATE_PREPARE
        this.setAvSessionPlayState({
          state: avSession.PlaybackState.PLAYBACK_STATE_PREPARE,
        });
        break;
      case 'pause':
        LogUtil.info(TAG, `Report : type = pause, data = ${JSON.stringify(data)}`);
        this.mCurrentPlayState = avSession.PlaybackState.PLAYBACK_STATE_PAUSE
        this.setAvSessionPlayState({
          state: avSession.PlaybackState.PLAYBACK_STATE_PAUSE,
        });
        break;
      case 'progress':
        this.setAvSessionPlayState({
          state: this.mCurrentPlayState,
          position: {
            // 播放位置
            elapsedTime: data['position'] as number, // 已用时间，单位毫秒（ms）
            updateTime: new Date().getTime() // 更新时间，单位毫秒（ms）
          },
          duration: data['duration'] as number // 当前媒体资源的时长
        });
        break;
    }
  }

  private setAvSessionPlayState(playbackState: avSession.AVPlaybackState) {
    if (this.mCurrentAVSession) {
      this.mCurrentAVSession.setAVPlaybackState(playbackState, (err: BusinessError) => {
        if (err) {
          LogUtil.error(TAG, `SetAVPlaybackState BusinessError: code: ${err.code}, message: ${err.message}`);
        } else {
          LogUtil.info(TAG, "SetAVPlaybackState successfully", JSON.stringify(playbackState));
        }
      });
    }
  }

  public async destroy() {
    await this.mCurrentAVSession?.deactivate();
    await this.mCurrentAVSession?.destroy();
    this.mCurrentAVSession = undefined;
    this.mRegisterFinished = false;
  }
}