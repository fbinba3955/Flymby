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
  castController: avSession.AVCastController | undefined = undefined;

  // 设置播控中心监听器
  setAvSessionListener(listener: AvSessionListener) {
    this.mAvSessionListener = listener;
  }

  // 创建媒体数据
  createMetadata(
    id: string,
    title: string,
    subTitle: string,
    duration: number,
    imageUrl: string
  ): avSession.AVMetadata {
    let metadata: avSession.AVMetadata = {
      assetId: id,
      title: title,
      subtitle: subTitle || '',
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
      this.mCurrentAVSession.on('playNext', () => this.mAvSessionListener?.sessionPlayNextCallback()); // 设置播放下一个监听事件
    }
    if (_actions.indexOf('playPrevious') >= 0) {
      this.mCurrentAVSession.on('playPrevious', () => this.mAvSessionListener?.sessionPlayPreviousCallback()); // 设置播放上一个监听事件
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
          LogUtil.debug(TAG, "SetAVPlaybackState successfully", JSON.stringify(playbackState));
        }
      });
    }
  }

  getAVCastController() {
    // 如支持投播，可使用下面接口监听设备连接状态的变化
    this.mCurrentAVSession?.on('outputDeviceChange', async (connectState: avSession.ConnectionState,
      device: avSession.OutputDeviceInfo) => {
      // 可以通过当前设备及设备连接状态来更新应用内播放界面的显示
      let currentDevice: avSession.DeviceInfo = device?.devices?.[0];
      if (currentDevice.castCategory === avSession.AVCastCategory.CATEGORY_REMOTE && connectState === avSession.ConnectionState.STATE_CONNECTED) { // 设备连接成功
        console.info(`Device connected: ${device}`);
        this.castController = await this.mCurrentAVSession?.getAVCastController();
        console.info('Succeeded in getting a cast controller');
        // 查询当前播放的状态
        let avPlaybackState = await this.castController?.getAVPlaybackState();
        console.info(`Succeeded in AVPlaybackState resource obtained: ${avPlaybackState}`);
        // 监听播放状态的变化
        this.castController?.on('playbackStateChange', 'all', (state: avSession.AVPlaybackState) => {
          console.info(`Succeeded in Playback state changed: ${state}`);
        });
        if (currentDevice.supportedProtocols === avSession.ProtocolType.TYPE_CAST_PLUS_STREAM) {
          LogUtil.info(TAG, 'This device supports cast+ streaming protocol');
          // 此设备支持cast+投播协议
        } else if (currentDevice.supportedProtocols === avSession.ProtocolType.TYPE_DLNA) {
          LogUtil.info(TAG, 'This device supports DLNA casting protocol');
          // 此设备支持DLNA投播协议
        }
        // 此设备支持chinaDRM，监听许可证请求事件，也可在发起DRM资源投播前监听。
        // if (currentDevice.supportedDrmCapabilities?.includes('3d5e6d35-9b9a-41e8-b843-dd3c6e72c42c')) {
        //   this.castController?.on('keyRequest', this.keyRequestCallback);
        // }
      }
    })
  }

  // 处理DRM许可证请求事件
  // private keyRequestCallback: avSession.KeyRequestCallback = async (assetId: string, requestData: Uint8Array) => {
  //   // 根据assetId获取对应的DRM url
  //   let drmUrl: string = 'http://license.xxx.xxx.com:8080/drmproxy/getLicense';
  //   // 从服务器获取许可证，具体实现可参考附录。
  //   let licenseResponseData = await this.getLicense(drmUrl, requestData);
  //   try {
  //     // 处理DRM许可证响应
  //     await this.castController?.processMediaKeyResponse(assetId, licenseResponseData);
  //   } catch (error) {
  //     console.error(`Failed to process the response corresponding to the media key. Error: ${error}`);
  //   }
  // }

  public async destroy() {
    await this.mCurrentAVSession?.deactivate();
    await this.mCurrentAVSession?.destroy();
    this.mCurrentAVSession = undefined;
    this.mRegisterFinished = false;
  }
}
