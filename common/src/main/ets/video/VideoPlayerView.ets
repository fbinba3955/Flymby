/**
 * 通用视频播放器组件
 * @description: 基于WlPlayer封装的可复用视频播放器组件
 * @author: 系统自动生成
 * @date: 2025/06/24
 */

import { Logger } from '../utils/Logger';
import { window } from "@kit.ArkUI";
import { common } from "@kit.AbilityKit";
import { ControlPanelView } from './ControlPanelView';
import { SubTitleInfo } from '../model/SubTitleInfo';
import { WlTrackInfoBean } from 'libwlmedia/src/main/ets/com/ywl5320/wlmedia/bean/WlTrackInfoBean';
import {
  WlAudioInterruptHint,
  WlAudioInterruptType,
  WlCodecType,
  WlCompleteType,
  WlComponentController,
  WlLoadStatus,
  WlPlayer,
  WlPlayModel,
  WlScaleType,
  WlTrackType
} from 'libwlmedia';
import { PlayerStatus } from './model';
import { StringUtil } from '../utils/StringUtil';
import { AvManager, AvSessionCallback } from './AvManager';
import { DialogUtil, LogUtil, ToastUtil } from '@pura/harmony-utils';
import { PreferencesManager } from '../utils/PreferencesManager';
import { DialogHelper, SpinType } from '@pura/harmony-dialog';
import { BusinessError } from '@kit.BasicServicesKit';
import { WidthHeightData } from '../model/WidthHeightData';

// 播放器状态枚举
export enum VideoPlayerStatus {
  IDLE,
  INITIALIZED,
  PREPARED,
  PLAYING,
  COMPLETED,
  PAUSED,
  STOPPED,
  RELEASED,
  ERROR
}

// 字幕数据模型
export class VideoSubTitleData {
  id?: number;
  startTime?: number;
  endTime?: number;
  text?: string;
}

// 播放器参数
export class VideoPlayerParam {
  playerType: string = 'default'; // 播放器类型，默认使用默认播放器, wl表示使用WlPlayer
  mediaUrl?: string; // 媒体URL
  coverUrl?: string; // 封面URL
  itemId?: string; // 播放内容ID
  itemName: string = '未知影片'; // 播放内容名称
  subName?: string; // 副标题
  autoPlay?: boolean = true; // 是否自动播放
  lastPlayedPercent?: number = 0; // 上次播放进度百分比，优先级高
  lastPlayedSecond?: number = 0; // 上次播放进度秒数，优先级低
  enableSubtitle?: boolean = true; // 是否启用字幕
  subtitleList?: VideoSubTitleData[]; // 字幕列表
  canLast?: boolean = false;
  canNext?: boolean = false;

  constructor() {
  }
}

// 播放器回调接口
export interface VideoPlayerCallback {
  onPrepared?: () => void;
  onPlaying?: () => void;
  onPaused?: () => void;
  onCompleted?: () => void;
  onError?: (error: string) => void;
  onTimeUpdate?: (currentTime: number, totalTime: number) => void;
}

/**
 * 字幕控制器
 */
export class VideoSubTitleViewController {
  startWatch = () => {
  };
  stopWatch = () => {
  };
}

/**
 * 字幕显示组件
 */
@Component
struct VideoSubTitleView {
  @Prop subTitleContentList: VideoSubTitleData[] = [];
  @Prop currentTime: number = 0;
  @Prop speed: string = '1f';
  controller: VideoSubTitleViewController = new VideoSubTitleViewController();
  @State currentOneSubTitle: VideoSubTitleData | null = null;
  private watchSubTitleTimer: number = 0;

  aboutToAppear(): void {
    this.controller.startWatch = () => {
      this.startWatchSubTitle();
    };
    this.controller.stopWatch = () => {
      this.stopWatchSubTitle();
    };
  }

  // 开始监听字幕变化
  startWatchSubTitle() {
    this.watchSubTitleTimer = setInterval(() => {
      if (this.subTitleContentList && this.subTitleContentList?.length > 0) {
        const _item = this.subTitleContentList.find((ele, i) => {
          return (ele?.startTime || 9999999999) <= this.currentTime && (ele.endTime || -1) >= this.currentTime;
        });
        if (!_item || (this.currentOneSubTitle as VideoSubTitleData)?.id === _item?.id) {
          return;
        }
        this.currentOneSubTitle = _item;
        Logger.info("字幕显示 id:", this.currentOneSubTitle?.id + "");
      }
    }, 10);
  }

  stopWatchSubTitle() {
    clearInterval(this.watchSubTitleTimer);
  }

  build() {
    if (this.currentOneSubTitle?.text) {
      Column() {
        Text(this.currentOneSubTitle?.text || '')
          .fontSize(18)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor(Color.Black)
      .opacity(0.6)
      .padding({
        left: 10,
        right: 10,
        top: 5,
        bottom: 5
      })
    }
  }
}

/**
 * 通用视频播放器组件
 */
@Component
export struct VideoPlayerView {
  private preferencesManager?: PreferencesManager
  @Prop @Watch("onPlayParamChange") param: VideoPlayerParam = new VideoPlayerParam(); // 播放器参数
  private avManager: AvManager = new AvManager()
  @State @Watch('watchPlayStatusChange') playerStatus: VideoPlayerStatus = VideoPlayerStatus.IDLE;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
  @State centerText: string = '--';
  @State centerTextShow: boolean = false;
  @State @Watch("watchSpeedChange") speed: string = '1f';
  @State windowWidth: number = 0;
  @State windowHeight: number = 0;
  @State loadingSubTitle: boolean = false;
  dialogId: string = ''; // 用于标识加载对话框
  private reportProgressListener: number = 0
  @State @Watch('watchPlayStatusChange') mPlayerStatus: PlayerStatus = PlayerStatus.IDLE
  // 控制面板相关
  @State indicatorVisible: boolean = false
  @State indicatorMainText: string = ""
  @State indicatorSubText: string = ""
  // 字幕和音轨相关
  @State subtitleTracks: SubTitleInfo[] = [];
  @State videoTracks: WlTrackInfoBean[] = [];
  @State audioTracks: WlTrackInfoBean[] = [];
  @State currentSubTitleIndex: number = -1;
  @State currentAudioTrackIndex: number = -1;
  // 页面相关
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  // 尺寸相关
  videoWidth: number = 0
  videoHeight: number = 0
  // 内置播放器相关
  private xComController: XComponentController = new XComponentController()
  private surfaceID: string = ''
  // WL播放器相关
  private wlComponentController: WlComponentController | null = null
  // wlmedia播放器相关
  private wlPlayer: WlPlayer | null = null
  @State mVideoTracks: WlTrackInfoBean[] | undefined = undefined
  @State mAudioTracks: WlTrackInfoBean[] | undefined = undefined
  @State mSubtitleTracks: SubTitleInfo[] | undefined = undefined
  @State mCurrentSubTitleIndex: number = 0 // 当前字幕索引,默认0。
  @State mCurrentAudioIndex: number = 0 // 当前音轨索引,默认0
  private mWindow: window.Window | undefined = undefined;
  private mSubTitleViewController: VideoSubTitleViewController = new VideoSubTitleViewController();
  private callback?: VideoPlayerCallback;

  @Builder
  customBuilder() {
  };

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  doReportPlay: (value: number) => void = () => {
  }; // 上报播放开始
  doReportProgress: (value: number, playStatus: PlayerStatus) => void = () => {
  }; // 上报播放进度
  doReportStop: (value: number) => void = () => {
  }; // 上报播放结束
  doNextEpisode: () => void = () => {
  }; // 播放下一集
  doLastEpisode: () => void = () => {
  }; // 播放上一集

  // 设置播放器回调
  setCallback(callback: VideoPlayerCallback) {
    this.callback = callback;
  }

  aboutToAppear() {
    this.setOrientation(this.screenMode);
    this.initWindowEvent();
    this.init();
  }

  aboutToDisappear() {
    this.cleanup();
  }

  initWindowEvent() {
    const context = getContext() as common.UIAbilityContext
    let win = context.windowStage.getMainWindowSync();
    this.mWindow = win
    this.mWindow?.setWindowLayoutFullScreen(true)
    this.mWindow?.on("windowSizeChange", size => {
      this.windowWidth = size.width
      this.windowHeight = size.height
      if (this.windowWidth > this.windowHeight) {
        this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
      } else {
        this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
      }
    })
    const whData: WidthHeightData = this.getWindowWH(this.mWindow)
    this.windowWidth = whData.width
    this.windowHeight = whData.height
    if (this.windowWidth > this.windowHeight) {
      this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
    } else {
      this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
    }
  }

  getWindowWH(windowClass: window.Window) {
    //获取窗口属性
    let properties = windowClass.getWindowProperties();
    let rect = properties.windowRect;
    const widthHeightData: WidthHeightData = new WidthHeightData(rect.width, rect.height)
    return widthHeightData
  }

  async init() {
    this.preferencesManager = new PreferencesManager(getContext())
    // 自动加载字幕初始化
    if (this.preferencesManager?.has("autoSubTitle")) {
      // this.mAutoSubTitle = this.preferencesManager?.get("autoSubTitle", 0) as number
    }
  }

  initWlPlayer() {
    // 创建wlmedia播放器实例
    if (!this.wlPlayer) {
      this.wlPlayer = new WlPlayer()
      this.setupWlPlayerCallbacks()
      this.wlComponentController = new WlComponentController(this.wlPlayer)
      // 设置不清屏
      this.wlPlayer.setClearLastVideoFrame(this.wlComponentController.getUniqueNum(), true)
    }
  }

  // 初始化内置播放器
  initInnerPlayer() {

  }

  // 播放参数发生变化时，开始播放
  onPlayParamChange() {
    if (this.param && this.isParamOk()) {
      const playerType = this.param.playerType || 'default';
      // 先初始化播放器
      if (playerType === 'wl') {
        this.initWlPlayer()
      } else {
        this.initInnerPlayer()
      }
      // 设置状态为INITIALIZED
      this.playerStatus = VideoPlayerStatus.INITIALIZED;
      // 初始化字幕，内置播放器使用
      if (playerType === 'default') {
        this.initSubtitleTracks()
      }

      // 设置数据源并准备播放
      if (playerType === 'wl') {
        // 设置播放参数
        this.wlPlayer?.setAutoPlay(false) // 自动播放
        this.wlPlayer?.setPlayModel(WlPlayModel.PLAYMODEL_AUDIO_VIDEO) // 播放音视频
        this.wlPlayer?.setCodecType(WlCodecType.WL_CODEC_AUTO) // 硬解码优先
        this.wlPlayer?.setVideoScale(this.wlComponentController?.getUniqueNum() || 0, WlScaleType.WL_SCALE_FIT)
        this.wlPlayer?.setSource(this.param.mediaUrl)
        this.wlPlayer?.prepare()
      }

    } else {
      ToastUtil.showToast("无可播放资源，请检查参数")
    }
  }

  // 参数是否可用，判断参数里面是否有mediaUrl
  isParamOk() {
    return !!this.param.mediaUrl
  }

  // 设置wlmedia播放器回调
  setupWlPlayerCallbacks() {
    if (!this.wlPlayer) {
      return
    }

    this.wlPlayer.setOnMediaInfoListener({
      onPrepared: () => {
        Logger.info("WlPlayer onPrepared");
        this.mPlayerStatus = PlayerStatus.PREPARED;
        // 获取当前视频的相关信息
        this.mVideoTracks = this.wlPlayer?.getVideoTracks()
        this.mAudioTracks = this.wlPlayer?.getAudioTracks()
        const wlSubtitleTracks = this.wlPlayer?.getSubtitleTracks() || []
        this.mSubtitleTracks = wlSubtitleTracks.map(trackInfo => {
          const _subTitleInfo = new SubTitleInfo()
          _subTitleInfo.title = trackInfo.language || '未知字幕'
          _subTitleInfo.subTitle = trackInfo.codecName?.toString() || '未知编码'
          return _subTitleInfo
        })
        if (this.mVideoTracks && this.mVideoTracks.length > 0) {
          const currentVideoTrackIndex = this.wlPlayer?.getVideoTrackIndex(WlTrackType.WL_TRACK_VIDEO)
          const track = this.mVideoTracks[currentVideoTrackIndex || 0]
          this.videoWidth = track.videoWidth
          this.videoHeight = track.videoHeight
        }

        // 设置一下当前的音轨与字幕
        this.wlPlayer?.setAudioTrackIndex(this.mCurrentAudioIndex)
        this.wlPlayer?.setSubtitleTrackIndex(this.mCurrentSubTitleIndex)

        // 异步准备好后，开始播放
        this.wlPlayer?.start();

        // 设置播放器的初始速度
        if (this.preferencesManager?.has("playSpeed")) {
          this.speed = this.preferencesManager?.get("playSpeed", "1f") as string
        }

        // 上报开始播放
        this.doReportPlay(this.currentTime)
      },
      onTimeInfo: (currentTime: number, bufferTime: number) => {
        // 时间回调，wlmedia返回的是秒，需要转换为毫秒
        this.currentTime = currentTime * 1000;
        // 获取总时长
        if (this.totalTime === 0) {
          const duration = this.wlPlayer?.getDuration() || 0;
          this.totalTime = duration * 1000;
          // 当总时长获取到后，尝试恢复播放位置（只执行一次）
          if (this.totalTime > 0) {
            if (this.param.lastPlayedPercent && this.param.lastPlayedPercent > 0) { // 百分比seek
              const seekTime = (this.totalTime / 1000) * this.param.lastPlayedPercent / 100
              this.wlPlayer?.seek(seekTime)
              this.currentTime = seekTime * 1000
            } else if (this.param.lastPlayedSecond && this.param.lastPlayedSecond > 0) { // 秒数seek
              this.wlPlayer?.seek(this.param.lastPlayedSecond)
              this.currentTime = this.param.lastPlayedSecond * 1000
            }
          }
        }
        // 上报播放进度到播控中心
        const progressInfo: Record<string, Object> = {
          "position": this.currentTime,
          "duration": this.totalTime,
        }
        this.avManager.report('progress', progressInfo)
      },
      onComplete: (wlCompleteType: WlCompleteType, msg: string) => {
        Logger.info(`WlPlayer onComplete: ${wlCompleteType}, ${msg}`);
        if (wlCompleteType === WlCompleteType.WL_COMPLETE_EOF) {
          // 正常播放完成
          this.mPlayerStatus = PlayerStatus.COMPLETED;
          this.onPlayComplete();
        } else if (wlCompleteType === WlCompleteType.WL_COMPLETE_ERROR) {
          // 播放出错
          this.mPlayerStatus = PlayerStatus.ERROR;
          ToastUtil.showToast(`播放出错: ${msg}`);
        } else if (wlCompleteType === WlCompleteType.WL_COMPLETE_HANDLE) {
          // 主动停止
          this.mPlayerStatus = PlayerStatus.STOPPED;
        }
      },
      onLoadInfo: (loadStatus: WlLoadStatus, progress: number, speed: number) => {
        Logger.info(`WlPlayer onLoadInfo: ${loadStatus}, progress: ${progress}, speed: ${speed}`);
        if (loadStatus === WlLoadStatus.WL_LOADING_STATUS_START) {

        } else if (loadStatus === WlLoadStatus.WL_LOADING_STATUS_FINISH) {

        }
      },
      onFirstFrameRendered: () => {
        Logger.info("WlPlayer onFirstFrameRendered");
        this.mPlayerStatus = PlayerStatus.PLAYING;
        this.startReportProgress();
      },
      onAutoPlay: () => {
        Logger.info("WlPlayer onAutoPlay");
        this.mPlayerStatus = PlayerStatus.PLAYING;
      },
      onSeekFinish: () => {
        Logger.info("WlPlayer onSeekFinish");
        DialogHelper.closeDialog(this.dialogId)
      },
      onAudioInterrupt: (type: WlAudioInterruptType, hint: WlAudioInterruptHint) => {
        LogUtil.error("WlPlayer", `onAudioInterrupt:${type.toString()}}- hint:${hint.toString()}`);
      }
    })
  }

  // 开始进度上报
  startReportProgress() {
    if (this.reportProgressListener) {
      clearInterval(this.reportProgressListener)
    }

    this.reportProgressListener = setInterval(() => {
      if (this.mPlayerStatus === PlayerStatus.PLAYING) {
        this.doReportProgress(this.currentTime, PlayerStatus.PLAYING)
      }
    }, 10000) // 每10秒上报一次进度
  }

  // 播放状态变化
  watchPlayStatusChange() {
    Logger.info("Player status changed: " + this.mPlayerStatus)
    switch (this.mPlayerStatus) {
      case PlayerStatus.PREPARED:
        // 在这里注册播控中心
        this.registerAVSession({
          onSuccess: () => { // 播控中心注册成功
            Logger.info("AVSession registered successfully")
          },
          onError: (error: BusinessError | string) => {
            Logger.error("AVSession registration failed", error.toString())
          }
        })
        break;
      case PlayerStatus.PLAYING:
        // 上报播放状态到播控中心
        this.avManager.report('play', {})
        break;
      case PlayerStatus.PAUSED:
        // 上报暂停状态到播控中心
        this.avManager.report('pause', {})
        break;
      case PlayerStatus.COMPLETED:
        // 播放完成，自动播放下一集
        this.onPlayComplete()
        break;
      default:
        break;
    }
  }

  // 注册播控中心
  registerAVSession(callback?: AvSessionCallback) {
    this.avManager.createAvSession(getContext(this), "flymbyWlPlayer", "video",
      this.avManager.createMetadata(this.param.itemId || '', this.param.subName || '', this.param.itemName || '',
        this.totalTime,
        this.param.coverUrl || ""), {
        onSuccess: type => {
          const self = this;
          LogUtil.info('registerAVSession - ', 'AVSession create success.');
          if (type === 'init') {
            this.avManager.setAvSessionListener({
              sessionPlayCallback() {
                self.play()
              },
              sessionStopCallback() {
                self.pause()
              },
              sessionPauseCallback() {
                self.pause()
              },
              sessionPlayNextCallback() {
                self.nextEpisode()
              },
              sessionPlayPreviousCallback() {
                self.lastEpisode()
              },
              sessionSeekCallback(position: number) {
                // wlmedia的seek方法参数是秒
                self.wlPlayer?.seek(position / 1000)
              },
              sessionFastForwardCallback(index?: number) {
                self.fastForward(-1)
              },
              sessionRewindCallback(index?: number) {
                self.backForward(-1)
              }
            })
            // 注册播控中心监听器
            this.avManager.initAvSessionListener(['play', 'pause', 'stop', 'fastForward', 'rewind', 'seek'])
          }
          callback?.onSuccess()
        },
        onError: (error: BusinessError | string) => {
          callback?.onError(error)
        }
      })
  }

  // 初始化字幕轨道
  initSubtitleTracks() {
    if (this.param.subtitleList && this.param.subtitleList.length > 0) {
      // this.subtitleTracks = this.param.subtitleList.map((item, index) => {
      //   const subtitleInfo = new SubTitleInfo();
      //   subtitleInfo.title = `字幕 ${index + 1}`;
      //   subtitleInfo.subTitle = item.text || '';
      //   return subtitleInfo;
      // });
    }
  }

  async loadVideo(url: string) {
    try {
      Logger.info('加载视频:', url);
      this.playerStatus = VideoPlayerStatus.PREPARED;
      // 设置默认总时长
      this.totalTime = 3600000; // 1小时，实际应从媒体文件获取

      if (this.param.autoPlay) {
        await this.play();
      }
    } catch (error) {
      Logger.error('加载视频失败:', error);
      this.playerStatus = VideoPlayerStatus.ERROR;
    }
  }

  // 播放完成处理
  onPlayComplete() {
    // 自动播放下一集
    if (this.param.canNext) {
      this.nextEpisode()
    } else {
      ToastUtil.showToast("已全部播放完毕")
    }
  }

  async play(): Promise<void> {
    try {
      if (this.param.playerType === 'wl') {
        if (!this.wlPlayer) {
          return
        }
        if (this.mPlayerStatus === PlayerStatus.PAUSED) {
          // 从暂停状态恢复播放
          this.wlPlayer.resume()
          this.mPlayerStatus = PlayerStatus.PLAYING
        }
      }
    } catch (error) {
      Logger.error('播放失败:', error);
      this.playerStatus = VideoPlayerStatus.ERROR;
    }
  }

  pause(): void {
    try {
      Logger.info('暂停播放');
      if (this.param.playerType === "wl") {
        if (!this.wlPlayer) {
          return
        }
        this.wlPlayer.pause()
        this.mPlayerStatus = PlayerStatus.PAUSED
      } else {

      }
    } catch (error) {
      Logger.error('暂停失败:', error);
    }
  }

  stop(): void {
    try {
      Logger.info('停止播放');
      this.playerStatus = VideoPlayerStatus.STOPPED;
    } catch (error) {
      Logger.error('停止失败:', error);
    }
  }

  seekTo(timeMs: number): void {
    try {
      let _seekTime = timeMs
      if (_seekTime < 0) {
        _seekTime = 30
      }
      const newTime = (this.currentTime / 1000) + _seekTime
      const maxTime = this.totalTime / 1000
      const targetTime = Math.min(newTime, maxTime)
      if (this.wlPlayer) {
        this.wlPlayer.seek(targetTime) // 单位是秒
      } else {

      }
      this.centerText = `快进 ${_seekTime}s`
      this.centerTextShow = true
      setTimeout(() => {
        this.centerTextShow = false
      }, 1000)
    } catch (error) {
      Logger.error('跳转失败:', error);
    }
  }

  // 设置播放速度
  watchSpeedChange() {
    if (!this.wlPlayer) return

    let speedValue = 1.0
    switch (this.speed) {
      case '1f':
        speedValue = 1.0
        break
      case '1.25f':
        speedValue = 1.25
        break
      case '1.5f':
        speedValue = 1.5
        break
      case '2f':
        speedValue = 2.0
        break
      default:
        speedValue = 1.0
        break
    }
    this.wlPlayer.setSpeed(speedValue)
  }

  // 开始时间更新
  startTimeUpdate() {
    setInterval(() => {
      if (this.playerStatus === VideoPlayerStatus.PLAYING) {
        this.currentTime += 1000; // 每秒增加1秒
        this.callback?.onTimeUpdate?.(this.currentTime, this.totalTime);
      }
    }, 1000);
  }

  // 快进
  fastForward(seekTime: number): void {
    if (this.param.playerType === 'wl') {
      if (!this.wlPlayer) return
      let _seekTime = seekTime
      if (_seekTime < 0) {
        _seekTime = 30
      }
      const newTime = (this.currentTime / 1000) + _seekTime
      const maxTime = this.totalTime / 1000
      const targetTime = Math.min(newTime, maxTime)

      this.wlPlayer.seek(targetTime) // 单位是秒
      this.indicatorMainText = `快进 ${_seekTime}s`
      this.indicatorVisible = true
      setTimeout(() => {
        this.indicatorVisible = false
      }, 1000)
    } else {
      Logger.warn('当前播放器不支持快进功能');
      ToastUtil.showToast("当前播放器不支持快进功能");
    }
  }

  // 快退
  backForward(seekTime: number): void {
    if (this.param.playerType === 'wl') {
      if (!this.wlPlayer) return
      let _seekTime = seekTime
      if (_seekTime < 0) {
        _seekTime = 15
      }
      const newTime = (this.currentTime / 1000) - _seekTime
      const targetTime = Math.max(newTime, 0)

      this.wlPlayer.seek(targetTime)
      this.indicatorMainText = `快退 ${_seekTime}s`
      this.indicatorVisible = true
      setTimeout(() => {
        this.indicatorVisible = false
      }, 1000)
    } else {
      Logger.warn('当前播放器不支持快退功能');
      ToastUtil.showToast("当前播放器不支持快退功能");
    }
  }

  // 上一集
  lastEpisode(): void {
    Logger.info('播放上一集');
    // 实现上一集逻辑
    if (this.doLastEpisode) {
      this.doLastEpisode();
    } else {
      ToastUtil.showToast("没有上一集可播放");
    }
  }

  // 下一集
  nextEpisode(): void {
    Logger.info('播放下一集');
    // 实现下一集逻辑
    if (this.doNextEpisode) {
      this.doNextEpisode();
    } else {
      ToastUtil.showToast("没有下一集可播放");
    }
  }

  // 切换屏幕模式
  changeScreenMode(): void {
    try {
      if (this.screenMode === window.Orientation.USER_ROTATION_LANDSCAPE) {
        this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
      } else if (this.screenMode === window.Orientation.USER_ROTATION_PORTRAIT) {
        this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
      }
    } catch (error) {
      Logger.error('切换屏幕模式失败:', error);
    }
  }

  // 设置窗口方向
  setOrientation(orientation: number) {
    this.mWindow?.setPreferredOrientation(orientation).then((data) => {
      console.log('setWindowOrientation: ' + orientation + ' Succeeded. Data: ' + JSON.stringify(data));
    }).catch((err: string) => {
      console.log('setWindowOrientation: Failed. Cause: ' + JSON.stringify(err));
    });
  }

  // 滑动进度条
  onSliding(value: number): void {
    this.centerTextShow = true;
    this.centerText = this.formatTime(value) + "/" + this.formatTime(this.totalTime);
  }

  // 滑动结束
  onSlideOver(value: number): void {
    this.seekTo(value);
    this.centerTextShow = false;
  }

  // 字幕切换
  onCurrentSubTitleChange(index: number, subtitleInfo: SubTitleInfo): void {
    this.currentSubTitleIndex = index;
    Logger.info(`切换字幕: ${index} - ${subtitleInfo.title}`);
  }

  // 音轨切换
  onCurrentAudioTrackChange(index: number, trackInfo: WlTrackInfoBean): void {
    this.currentAudioTrackIndex = index;
    Logger.info(`切换音轨: ${index} - ${trackInfo.language}`);
  }

  cleanup() {
    this.mSubTitleViewController?.stopWatch();
    if (this.reportProgressListener) {
      clearInterval(this.reportProgressListener)
    }
  }

  build() {
    Stack() {
      if (this.param.playerType == 'wl') {
        // 最底层，播放视频 - 使用wlmedia的XComponent
        XComponent({
          id: 'wlVideoXComponent',
          type: 'surface',
          controller: this.wlComponentController
        })
          .onLoad(() => {
          })
          .width("100%")
          .height("100%")
          .onClick(() => {
          })
      } else {
        XComponent({
          id: 'videoXComponent',
          type: 'surface',
          controller: this.xComController
        })
          .onLoad(async () => {
            this.surfaceID = this.xComController.getXComponentSurfaceId()
          })
          .onClick(() => {

          })
          .width("100%")
          .height("100%")
          .onClick(() => {
          })
      }

      // 控制条层
      ControlPanelView({
        canLast: this.param.canLast,
        canNext: this.param.canNext,
        subtitleTracks: this.mSubtitleTracks,
        videoTracks: this.mVideoTracks,
        audioTracks: this.mAudioTracks,
        currentSubTitleIndex: this.mCurrentSubTitleIndex,
        currentAudioTrackIndex: this.mCurrentAudioIndex,
        videoPlayerParam: this.param,
        speed: this.speed,
        currentTime: this.currentTime,
        totalTime: this.totalTime,
        playing: this.mPlayerStatus === PlayerStatus.PLAYING,
        itemName: this.param.itemName,
        subName: this.param.subName,
        loadingSubTitle: false,
        fastForward: (seekTime): void => this.fastForward(seekTime),
        backForward: (seekTime): void => this.backForward(seekTime),
        lastEpisode: (): void => this.lastEpisode(),
        nextEpisode: (): void => this.nextEpisode(),
        changeScreenMode: (): void => this.changeScreenMode(),
        windowHeight: px2vp(this.windowHeight),
        windowWidth: px2vp(this.windowWidth),
        indicatorVisible: this.indicatorVisible,
        indicatorSubText: this.indicatorSubText,
        indicatorMainText: this.indicatorMainText,
        onSlideOver: value => {
          // 使用wlmedia的seek方法
          this.wlPlayer?.seek(value / 1000)
          this.indicatorVisible = false
        },
        onSliding: value => {
          this.indicatorVisible = true
          this.indicatorMainText = StringUtil.number2time(value) + "/" + StringUtil.number2time(this.totalTime)
        },
        pause: (): void => this.pause(),
        play: (): Promise<void> => this.play(),
        onSpeedChange: (speed: string): void => {
          this.speed = speed
        },
        onCurrentSubTitleChange: (index: number): void => {
          if (this.wlPlayer) {
            this.wlPlayer.setSubtitleTrackIndex(index)
            this.mCurrentSubTitleIndex = index
          }
        },
        onCurrentAudioTrackChange: (index: number): void => {
          if (this.wlPlayer) {
            this.wlPlayer.setAudioTrackIndex(index)
            this.mCurrentAudioIndex = index
          }
        },
      })
    }
    .width("100%")
    .height("100%")
    .backgroundColor(Color.Black)
  }

  // 格式化时间显示
  private formatTime(timeMs: number): string {
    const totalSeconds = Math.floor(timeMs / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    if (hours > 0) {
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString()
        .padStart(2, '0')}`;
    }
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }
}
