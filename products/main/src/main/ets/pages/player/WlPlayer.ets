import { PlayerParam } from "../../viewmodel/navigation-param/PlayerParam";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import LoadingDialogView from "../../view/Dialog/LoadingDialogView";
import { Logger } from "@ohos/common";
import StringUtil from "../../utils/StringUtil";
import { window } from "@kit.ArkUI";
import { WidthHeightData } from "../../viewmodel/common/WidthHeightData";
import UiUtils from "../../utils/UiUtil";
import { EpisodesItem } from "../../viewmodel/response/EpisodesResponse";
import { Item } from "../../viewmodel/response/NextUpResponse";
import ResponseResult from "../../api/ResponseResult";
import { MediaRequest } from "../../api/emby/MediaRequest";
import { PlayUrlParams } from "../../viewmodel/media/PlayUrlParams";
import { common } from "@kit.AbilityKit";
import { Common } from '../../api/Common';
import { PreferencesManager } from "../../utils/PreferencesManager";
import { EpisodeDetailResponse, MediaStream } from "../../viewmodel/response/EpisodeDetailResponse";
import { SubTitleData } from "../../viewmodel/media/SubTitleData";
import { ControlPanelView } from "./component/ControlPanelView";
import { InfoShowView } from "./component/InfoShowView";
import { calculatePlayerSize } from "./util";
import { CalculatePlayerSizeParam } from "./model/CalculatePlayerSizeData";
import { PlayerStatus } from "./model";
import { doReportPlay, doReportProgress, doReportStop } from "./ReportUtil";
import { NetSpeedManager } from "./manager/NetSpeedManager";
import { SubTitleViewController } from "./component/SubTitleView";
import { AppUtil, LogUtil } from "@pura/harmony-utils";
import { AvManager, AvSessionCallback } from "./AvManager";
import { Global } from "../../constants/Global";
// wlmedia库导入
import { WlPlayer, WlComponentController, WlCompleteType,
  WlLoadStatus, WlSourceType, WlSeekType, WlPlayModel, WlTrackType,
  WlCodecType, WlScaleType, WlAudioInterruptType, WlAudioInterruptHint } from 'libwlmedia';

@Builder
export function WlPlayerBuilder(name: string, playerParam: PlayerParam) {
  WlPlayerPage({ param: playerParam })
}

@Component
struct WlPlayerPage {

  build() {
    NavDestination() {
      Stack() {
        // 最底层，播放视频 - 使用wlmedia的XComponent
        XComponent({
          id: 'wlVideoXComponent',
          type: 'surface',
          controller: this.wlComponentController
        })
          .onLoad(() => {
            this.onXComponentLoad()
          })
          .width("100%")
          .height("100%")
          .backgroundColor($r("app.color.red"))
          .onClick(() => {
            Logger.info("click wl player");
            this.showAndRefreshControlPanel()
          })
        // 信息显示层 整层常驻显示
        InfoShowView({
          centerTextShow: this.centerTextShow,
          centerText: this.centerText,
          currentTime: this.currentTime,
          speed: this.speed,
          subTitleContentList: this.mSubTitleContentList,
          subTitleViewController: this.mSubTitleViewController
        }) {
        }
        // 控制条层
        ControlPanelView({
          canLast: this.mCanLast,
          canNext: this.mCanNext,
          subTitleList: this.mSubTitleList,
          currentSubTitleIndex: this.mCurrentSubTitleIndex,
          speed: this.speed,
          currentTime: this.currentTime,
          totalTime: this.totalTime,
          playing: this.mPlayerStatus === PlayerStatus.PLAYING,
          itemName: this.itemName,
          subName: this.subName,
          currentNetDxSpeed: this.currentNetDxSpeed,
          loadingSubTitle: this.mLoadingSubTitle,
          fastForward: (seekTime): void => this.fastForward(seekTime),
          backForward: (seekTime): void => this.backForward(seekTime),
          lastEpisode: (): void => this.lastEpisode(),
          nextEpisode: (): void => this.nextEpisode(),
          changeScreenMode: (): void => this.changeScreenMode(),
          onSlideOver: value => {
            this.mSeekRecordTime = value
            this.loadingController.open()
            // 使用wlmedia的seek方法
            this.wlPlayer?.seek(value / 1000)
            this.centerTextShow = false
          },
          onSliding: value => {
            this.centerTextShow = true
            this.centerText = StringUtil.number2time(value) + "/" + StringUtil.number2time(this.totalTime)
            this.controlPanelShowCountDownTime = 8
          },
          pause: (): void => this.pause(),
          play: (): Promise<void> => this.play(),
          onSpeedChange: (speed: string): void => {
            this.speed = speed
          },
          onCurrentSubTitleChange: (index: number): void => {
            this.mCurrentSubTitleIndex = index
          }
        })
      }
      .width("100%")
      .height("100%")
      .backgroundColor($r('app.color.background_dark'))
    }
    .hideTitleBar(true)
    .onShown(() => {
      this.onShown()
    })
    .onHidden(() => {
      this.onHidden()
    })
    .onWillAppear(() => {
      this.onWillAppear()
    })
    .onWillDisappear(() => {
      this.onWillDisappear()
    })
  }

  // 路由相关
  param: PlayerParam = new PlayerParam()
  @Consume('navPathStack') navPathStack: NavPathStack
  private preferencesManager?: PreferencesManager
  private avManager: AvManager = new AvManager()

  // wlmedia播放器相关
  private wlPlayer: WlPlayer | null = null
  private wlComponentController: WlComponentController | null = null
  @State @Watch('watchPlayStatusChange') mPlayerStatus: PlayerStatus = PlayerStatus.IDLE
  private mSeekRecordTime: number = -1 // seek之前记录的当前的播放进度
  private mAutoSubTitle: number = 0 // 自动开启中文字幕
  private mSubTitleViewController: SubTitleViewController = new SubTitleViewController()
  @State mLoadingSubTitle: boolean = false // 加载字幕中

  // 播放内容相关
  @State mediaUrl: string | undefined = undefined
  @State videoType: string = 'Series'
  @State itemId: string | undefined = undefined
  @State itemName: string | undefined = undefined
  @State subName: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodeList: EpisodesItem[] | undefined = undefined // 待播放剧集列表
  @State mMovieDetail: EpisodeDetailResponse | undefined = undefined // 电影信息
  @State mCurrentEpisodeInfo: Item | EpisodesItem | undefined = undefined // 当前集的信息
  @State @Watch('watchSubTitleListChange') mSubTitleList: MediaStream[] | undefined = undefined // 字幕列表，原始信息
  @State mSubTitleMenuList: MenuElement[] | undefined = undefined // 字幕列表
  @State mSubTitleContent: string | undefined = undefined // 当前字幕内容
  @State mSubTitleContentList: SubTitleData[] | undefined = undefined // 字幕列表
  @State @Watch('watchCurrentSubTitleChange') mCurrentSubTitleIndex: number = -1 // 当前字幕索引,默认-1不使用字幕。
  @State @Watch('watchCurrentIndexChange') mCurrentIndex: number = 0
  @State playbackInfo: PlaybackResponse | undefined = undefined // 播放信息

  // 页面相关
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示
  @State mCurrentOneSubTitle: SubTitleData | undefined = undefined // 当前显示的单条字幕内容, 有内容就显示字幕
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时
  controlPanelShowEventId: number | undefined = undefined
  private mNetSpeedManager: NetSpeedManager = new NetSpeedManager()
  @State currentNetDxSpeed: string = '0KB/s'; // 网速
  @State aspRatio: number = 0.5;
  @State currentTime: number = 0; // 当前时间 单位是毫秒
  @State totalTime: number = 0; // 影片总时间 单位是毫秒
  @State mLoadingText: string | undefined = '加载中…'

  // 前一次的流量
  lastRxBytes: number = -1;
  isWatchSpeed: boolean = false
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: this.mLoadingText || '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })

  // 控制相关
  @State @Watch("watchSpeedChange") speed: string = '1f';
  @State mCanLast: boolean = false
  @State mCanNext: boolean = false
  @State showControlPanel: boolean = false
  @State mDestroyPage: boolean = false;
  private reportProgressListener: number = 0

  // 尺寸相关
  videoWidth: number = 0
  videoHeight: number = 0
  @State windowWidth: number = 0
  windowHeight: number = 0
  mWindow: window.Window | undefined = undefined

  // -------- 逻辑内容 ---------

  onWillAppear() {
    this.preferencesManager = new PreferencesManager(getContext())
    // 自动加载字幕初始化
    if (this.preferencesManager?.has("autoSubTitle")) {
      this.mAutoSubTitle = this.preferencesManager?.get("autoSubTitle", 0) as number
    }
    this.initWindowEvent()
    this.initSys()
    this.init()


  }

  onWillDisappear() {
    this.stopReportProgress()
    if (this.videoType !== 'single') {
      doReportStop(this.playbackInfo as PlaybackResponse, this.itemId || '', this.currentTime)
    }
    this.isWatchSpeed = false
    this.mNetSpeedManager.isWatchSpeed = false
    // 释放wlmedia播放器资源
    this.wlPlayer?.release()
    this.wlPlayer = null
    this.avManager?.removeAvSessionListener()
    this.avManager?.destroy()
  }

  onShown() {
    // 屏幕常亮
    AppUtil.setWindowKeepScreenOn(true)
    this.setOrientation(this.screenMode);
    // 轮训字幕
    this.mSubTitleViewController?.startWatch()
  }

  onHidden() {
    // 关闭屏幕常亮
    AppUtil.setWindowKeepScreenOn(false)
    this.mSubTitleViewController?.stopWatch()
  }

  initWindowEvent() {
    let context = getContext(this) as common.UIAbilityContext;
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
      this.autoFixVideoSize()
    })
    const whData: WidthHeightData = UiUtils.getWindowWH(this.mWindow)
    this.windowWidth = whData.width
    this.windowHeight = whData.height
  }

  initSys() {
    // 初始化网络监控
    this.isWatchSpeed = true
    this.mNetSpeedManager.isWatchSpeed = true
    this.mNetSpeedManager.startWatchSpeed()
    this.mNetSpeedManager.onNetSpeedChange = (value: string) => {
      this.currentNetDxSpeed = value
    }
  }

  async init() {
    // 创建wlmedia播放器实例
    if (!this.wlPlayer) {
      this.wlPlayer = new WlPlayer()
      this.setupWlPlayerCallbacks()
      this.wlComponentController = new WlComponentController(this.wlPlayer)
      // 设置不清屏
      this.wlPlayer.setClearLastVideoFrame(this.wlComponentController.getUniqueNum(), true)
    }

    this.videoType = this.param.videoType || ''
    if (this.videoType === 'list') { // 播放列表
      this.mEpisodeList = this.param.items
      this.mCurrentIndex = this.param.currentIndex || 0 // 触发watch
    } else if (this.videoType === 'single') { // 单视频
      this.itemName = this.param.itemName
      this.subName = this.param.subName
      this.mediaUrl = this.param.mediaUrl
    } else if (this.videoType === 'Movie') { // 电影
      this.mMovieDetail = this.param.item
      this.itemName = this.mMovieDetail?.Name
      this.loadMovieVideo()
    }
  }

  // 设置wlmedia播放器回调
  setupWlPlayerCallbacks() {
    if (!this.wlPlayer) return

    this.wlPlayer.setOnMediaInfoListener({
      onPrepared: () => {
        Logger.info("WlPlayer onPrepared");
        this.mPlayerStatus = PlayerStatus.PREPARED;
        const tracks = this.wlPlayer?.getVideoTracks()
        if (tracks && tracks.length > 0) {
          const currentVideoTrackIndex = this.wlPlayer?.getVideoTrackIndex(WlTrackType.WL_TRACK_VIDEO)
          const track = tracks[currentVideoTrackIndex || 0]
          this.videoWidth = track.videoWidth
          this.videoHeight = track.videoHeight
        }
        // 异步准备好后，开始播放
        this.wlPlayer?.start();
      },
      onTimeInfo: (currentTime: number, bufferTime: number) => {
        // 时间回调，wlmedia返回的是秒，需要转换为毫秒
        this.currentTime = currentTime * 1000;
        // 获取总时长
        if (this.totalTime === 0) {
          const duration = this.wlPlayer?.getDuration() || 0;
          this.totalTime = duration * 1000;
        }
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
          UiUtils.toast(`播放出错: ${msg}`);
        } else if (wlCompleteType === WlCompleteType.WL_COMPLETE_HANDLE) {
          // 主动停止
          this.mPlayerStatus = PlayerStatus.STOPPED;
        }
      },
      onLoadInfo: (loadStatus: WlLoadStatus, progress: number, speed: number) => {
        Logger.info(`WlPlayer onLoadInfo: ${loadStatus}, progress: ${progress}, speed: ${speed}`);
        if (loadStatus === WlLoadStatus.WL_LOADING_STATUS_START) {
          this.loadingController.open();
        } else if (loadStatus === WlLoadStatus.WL_LOADING_STATUS_FINISH) {
          this.loadingController.close();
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
        this.loadingController.close();
        this.mSeekRecordTime = -1;
      },
      onAudioInterrupt: (type: WlAudioInterruptType, hint: WlAudioInterruptHint) => {
        LogUtil.error("WlPlayer", `onAudioInterrupt:${type.toString()}}- hint:${hint.toString()}`);
      }
    })
  }

  // XComponent加载完成回调
  onXComponentLoad() {
    if (this.wlPlayer && !this.wlComponentController) {
      // 如果已经有媒体URL，开始播放
      if (this.mediaUrl) {
        this.playWithWlPlayer()
      }
    }
  }

  // 使用wlmedia播放器播放
  playWithWlPlayer() {
    if (!this.wlPlayer || !this.mediaUrl) return

    Logger.info("WlPlayer playing url: " + this.mediaUrl)

    // 设置播放参数
    this.wlPlayer.setAutoPlay(false) // 自动播放
    this.wlPlayer.setPlayModel(WlPlayModel.PLAYMODEL_AUDIO_VIDEO) // 播放音视频
    this.wlPlayer.setCodecType(WlCodecType.WL_CODEC_AUTO) // 硬解码优先
    this.wlPlayer.setVideoScale(this.wlComponentController?.getUniqueNum() || 0, WlScaleType.WL_SCALE_FIT)

    // 设置数据源并准备播放
    this.wlPlayer.setSource(this.mediaUrl)
    this.wlPlayer.prepare()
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

  // 播放状态变化
  watchPlayStatusChange() {
    Logger.info("Player status changed: " + this.mPlayerStatus)
  }

  // 播放剧集切换时，触发
  watchCurrentIndexChange() {
    if (this.mCurrentIndex > 0) {
      this.loadVideo()
    }
  }

  // 字幕列表变化
  watchSubTitleListChange() {
    if (this.mAutoSubTitle) {
      // 找到其中的中文字幕
      const subTitleItem =
        this.mSubTitleList?.find(ele => ele.DisplayTitle?.toLowerCase().indexOf('chinese') >= 0)
      // 默认选择中文字幕
      this.mCurrentSubTitleIndex = subTitleItem?.Index || -1
    }
  }

  // 当前字幕变化
  watchCurrentSubTitleChange() {
    if (this.mPlayerStatus === PlayerStatus.PLAYING || this.mPlayerStatus === PlayerStatus.PAUSED ||
      this.mPlayerStatus === PlayerStatus.INITIALIZED) {
      this.loadSubTitle()
    }
  }

  // 加载字幕
  async loadSubTitle() {
    if (this.mCurrentSubTitleIndex >= 0 && this.itemId && this.playbackInfo?.MediaSources?.[0].Id) {
      const subTitleUrl =
        MediaRequest.getSubTitleUrl(this.itemId, this.playbackInfo?.MediaSources?.[0].Id, this.mCurrentSubTitleIndex,
          'srt')
      this.mLoadingSubTitle = true
      const response: ResponseResult = await MediaRequest.getSubTitleContent(subTitleUrl)
      this.mLoadingSubTitle = false
      if (response.errorCode !== 0) {
        UiUtils.toast("获取字幕内容失败")
        throw Error('获取字幕内容失败')
      }
      this.mSubTitleContent = response.data as string
      this.mSubTitleContentList = StringUtil.parseSrt(this.mSubTitleContent)
    }
  }

  // 加载视频
  async loadVideo() {
    this.mCurrentEpisodeInfo = this.mEpisodeList?.find(ele => ele.IndexNumber === this.mCurrentIndex) as EpisodesItem
    this.itemId = this.mCurrentEpisodeInfo?.Id
    this.itemName =
      `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
    this.subName = this.mCurrentEpisodeInfo?.Name
    UiUtils.toast('开始播放:' + this.itemName + " - " + this.subName)
    if (this.mCurrentEpisodeInfo || this.mMovieDetail) {
      const _playInfo = await this.getPlaybackInfo()
      // 设置当前的字幕列表
      this.mSubTitleList = _playInfo?.MediaSources?.[0].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
      this.loadSubTitle()
    }
    // 刷新上一集按钮状态
    this.changeLastButtonStatue()
    // 刷新下一集按钮状态
    this.changeNextButtonStatue()
  }

  async loadMovieVideo() {
    this.itemId = this.mMovieDetail?.Id
    this.itemName = this.mMovieDetail?.Name
    UiUtils.toast('开始播放:' + this.itemName)
    if (this.mMovieDetail) {
      const _playInfo = await this.getPlaybackInfo()
      // 设置当前的字幕列表
      this.mSubTitleList = _playInfo?.MediaSources?.[0].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
      this.loadSubTitle()
    }
  }

  // 横竖屏转换
  changeScreenMode() {
    if (this.screenMode === window.Orientation.USER_ROTATION_LANDSCAPE) {
      this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
    } else if (this.screenMode === window.Orientation.USER_ROTATION_PORTRAIT) {
      this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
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

  // 重新计算播放器宽高
  autoFixVideoSize() {
    const playerSize = calculatePlayerSize(new CalculatePlayerSizeParam(
      this.windowWidth, this.windowHeight, this.videoWidth, this.videoHeight
    ))
    // wlmedia会自动处理视频尺寸适配
    Logger.info(`Player size calculated: ${playerSize.playerWidth}x${playerSize.playerHeight}`)
  }

  // 获取播放信息
  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.postPlaybackInfo(this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return
    }
    this.playbackInfo = response.data as PlaybackResponse
    let directUrl: string | null = null // 直连地址
    if (this.playbackInfo?.MediaSources?.length > 0) {
      const firstMediaSource: MediaSource = this.playbackInfo.MediaSources[0]
      directUrl = firstMediaSource.DirectStreamUrl
      if (directUrl) {
        this.mediaUrl = MediaRequest.getEmbyBaseUrl() + directUrl
      } else {
        const playUrlParam: PlayUrlParams = {
          PlaySessionId: this.playbackInfo?.PlaySessionId,
          api_key: Global.currentServerInfo?.accessToken,
          MediaSourceId: firstMediaSource.Id,
          ItemId: this.itemId,
          DeviceId: Common.embyDeviceId,
          Container: firstMediaSource.Container
        }
        this.mediaUrl = MediaRequest.getPlayUrl(playUrlParam)
      }
      Logger.info('playbackInfo', JSON.stringify(this.playbackInfo))
      Logger.info("mediaUrl", this.mediaUrl)
      this.playWithWlPlayer()
    } else {
      UiUtils.toast("无可播放资源")
    }
    return this.playbackInfo
  }

  // 播放
  async play(freshStart: boolean = false): Promise<void> {
    if (!this.wlPlayer) return

    if (freshStart || this.mPlayerStatus === PlayerStatus.IDLE) {
      // 首次播放或重新开始
      this.playWithWlPlayer()
    } else if (this.mPlayerStatus === PlayerStatus.PAUSED) {
      // 从暂停状态恢复播放
      this.wlPlayer.resume()
      this.mPlayerStatus = PlayerStatus.PLAYING
    }
  }

  // 暂停
  pause() {
    if (!this.wlPlayer) return

    this.wlPlayer.pause()
    this.mPlayerStatus = PlayerStatus.PAUSED
  }

  // 快进
  fastForward(seekTime: number) {
    if (!this.wlPlayer) return
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 30
    }
    const newTime = (this.currentTime / 1000) + _seekTime
    const maxTime = this.totalTime / 1000
    const targetTime = Math.min(newTime, maxTime)

    this.wlPlayer.seek(targetTime) // 单位是秒
    this.centerText = `快进 ${_seekTime}s`
    this.centerTextShow = true
    setTimeout(() => {
      this.centerTextShow = false
    }, 2000)
  }

  // 快退
  backForward(seekTime: number) {
    if (!this.wlPlayer) return
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 15
    }
    const newTime = (this.currentTime / 1000) - _seekTime
    const targetTime = Math.max(newTime, 0)

    this.wlPlayer.seek(targetTime)
    this.centerText = `快退 ${_seekTime}s`
    this.centerTextShow = true
    setTimeout(() => {
      this.centerTextShow = false
    }, 2000)
  }

  // 上一个按钮状态切换
  changeLastButtonStatue() {
    Logger.info("showLastButton", this.videoType, this.mCurrentIndex + "")
    // 类型正确
    const typeOk = this.videoType === 'list'
    // 当前播放集数大于0
    const indexOk = this.mCurrentIndex > 0
    // 当前集数不是第一个
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const notFirstOk = currentIndex > 0
    this.mCanLast = !!(typeOk && indexOk && notFirstOk)
  }

  // 下一集按钮状态切换
  changeNextButtonStatue() {
    Logger.info("showNextButton", this.videoType, this.mCurrentIndex + "")
    // 类型正确
    const typeOk = this.videoType === 'list'
    // 当前播放集数大于0
    const indexOk = this.mCurrentIndex > 0
    // 当前集数不是最后一个
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const episodeListLength = this.mEpisodeList?.length || 0
    const notLastOk = currentIndex > -1 && currentIndex < episodeListLength - 1
    this.mCanNext = !!(typeOk && indexOk && notLastOk)
  }

  // 执行上一个
  lastEpisode() {
    this.mSeekRecordTime = -1
    // 根据this.mCurrentIndex找到上一个集数
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    if (currentIndex >= 0 && currentIndex > 0) {
      this.mCurrentIndex = (this.mEpisodeList && this.mEpisodeList[currentIndex - 1].IndexNumber) || 0
    } else {
      UiUtils.toast("已经是第一集")
    }
  }

  // 执行下一个
  nextEpisode() {
    this.mSeekRecordTime = -1
    // 根据this.mCurrentIndex找到下一个集数
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const episodeListLength = this.mEpisodeList?.length || 0
    if (currentIndex >= 0 && currentIndex < episodeListLength - 1) {
      this.mCurrentIndex = (this.mEpisodeList && this.mEpisodeList[currentIndex + 1].IndexNumber) || 0
    } else {
      UiUtils.toast("已经是最后一集")
    }
  }

  // 播放完成处理
  onPlayComplete() {
    // 自动播放下一集
    if (this.mCanNext) {
      this.nextEpisode()
    } else {
      UiUtils.toast("播放完成")
    }
  }

  // 显示并刷新控制面板
  showAndRefreshControlPanel() {
    this.showControlPanel = true
    this.controlPanelShowCountDownTime = 8

    if (this.controlPanelShowEventId) {
      clearInterval(this.controlPanelShowEventId)
    }

    this.controlPanelShowEventId = setInterval(() => {
      this.controlPanelShowCountDownTime--
      if (this.controlPanelShowCountDownTime <= 0) {
        this.showControlPanel = false
        if (this.controlPanelShowEventId) {
          clearInterval(this.controlPanelShowEventId)
          this.controlPanelShowEventId = undefined
        }
      }
    }, 1000)
  }

  // 开始进度上报
  startReportProgress() {
    if (this.reportProgressListener) {
      clearInterval(this.reportProgressListener)
    }

    this.reportProgressListener = setInterval(() => {
      if (this.playbackInfo && this.itemId && this.mPlayerStatus === PlayerStatus.PLAYING) {
        doReportProgress(this.playbackInfo, this.itemId, this.currentTime, PlayerStatus.PLAYING)
      }
    }, 10000) // 每10秒上报一次进度
  }

  // 停止进度上报
  stopReportProgress() {
    if (this.reportProgressListener) {
      clearInterval(this.reportProgressListener)
      this.reportProgressListener = 0
    }
  }
}
