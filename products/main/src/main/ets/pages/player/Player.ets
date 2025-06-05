import { PlayerParam } from "../../viewmodel/navigation-param/PlayerParam";
import { media } from "@kit.MediaKit";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import LoadingDialogView from "../../view/Dialog/LoadingDialogView";
import { Logger } from "@ohos/common";
import { BusinessError } from "@kit.BasicServicesKit";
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


@Builder
export function PlayerBuilder(name: string, playerParam: PlayerParam) {
  Player({ param: playerParam })
}

@Component
struct Player {

  build() {
    NavDestination() {
      Stack() {
        // 最底层，播放视频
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
          .aspectRatio(this.aspRatio)
          .onClick(() => {
            Logger.info("click player");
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
          subtitleTracks: this.mSubTitleList,
          currentSubTitleIndex: this.mCurrentSubTitleIndex,
          speed: this.speed,
          currentTime: this.currentTime,
          totalTime: this.totalTime,
          playing: this.mPlayerStatus === PlayerStatus.PLAYING,
          itemName: this.itemName,
          subName: this.subName,
          currentNetDxSpeed: this.currentNetDxSpeed,
          loadingSubTitle: this.mLoadingSubTitle,
          windowWidth: this.windowWidth,
          windowHeight: this.windowHeight,
          fastForward: (seekTime): void => this.fastForward(seekTime),
          backForward: (seekTime): void => this.backForward(seekTime),
          lastEpisode: (): void => this.lastEpisode(),
          nextEpisode: (): void => this.nextEpisode(),
          changeScreenMode: (): void => this.changeScreenMode(),
          onSlideOver: value => {
            this.mSeekRecordTime = value
            this.loadingController.open()
            this.avPlayer?.seek(value, media.SeekMode.SEEK_CLOSEST)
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
  // 播放器相关
  private avPlayer: media.AVPlayer | undefined = undefined
  xComController: XComponentController = new XComponentController()
  private surfaceID: string = ''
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
  // 手势相关
  gestureStartX: number = 0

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
    this.unregisterAVPlayerCallback(this.avPlayer as media.AVPlayer)
    this.avPlayer?.release()
    this.avPlayer = undefined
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
    if (!this.avPlayer) {
      // 创建avPlayer实例对象
      this.avPlayer = await media.createAVPlayer()
      this.registerAVPlayerCallback(this.avPlayer)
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

  // 设置播放速度
  watchSpeedChange() {
    switch (this.speed) {
      case '1f':
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X)
        break
      case '1.25f':
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_25_X)
        break
      case '1.5f':
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_50_X)
        break
      case '2f':
        this.avPlayer?.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_2_00_X)
        break
      default:
        break
    }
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
    if (playerSize.playerWidth > 0 && playerSize.playerHeight > 0) {
      this.xComController.setXComponentSurfaceRect({
        surfaceWidth: playerSize.playerWidth,
        surfaceHeight: playerSize.playerHeight
      });
    }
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
      this.play(true)
    } else {
      UiUtils.toast("无可播放资源")
    }
    return this.playbackInfo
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

  // 开始播放
  async play(reset = false) {
    if (reset) {
      // 重置资源，AVPlayer重新进入idle状态，允许更换资源url。
      if (this.mPlayerStatus !== PlayerStatus.IDLE) {
        await this.avPlayer?.reset()
      }
      if (this.avPlayer) {
        this.avPlayer.url = this.mediaUrl
      }
    } else {
      this.avPlayer?.play()
    }
  }

  // 暂停
  pause() {
    this.avPlayer?.pause()
  }

  // 快进
  fastForward(seekTime: number = 30 * 1000) {
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 30 * 1000
    }
    let _seekTimeText = _seekTime / 1000
    this.centerText = ">> " + _seekTimeText
    this.centerTextShow = true
    this.loadingController.open()
    this.mSeekRecordTime = this.currentTime + _seekTime
    this.avPlayer?.seek(this.currentTime + _seekTime, media.SeekMode.SEEK_NEXT_SYNC)
  }

  // 快退
  backForward(seekTime: number = 15 * 1000) {
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 15 * 1000
    }
    let _seekTimeText = _seekTime / 1000
    this.centerText = "<< " + _seekTimeText
    this.centerTextShow = true
    this.loadingController.open()
    this.mSeekRecordTime = this.currentTime - _seekTime
    this.avPlayer?.seek(this.currentTime - _seekTime, media.SeekMode.SEEK_PREV_SYNC)
  }

  // 监控播放器状态变化
  watchPlayStatusChange() {
    switch (this.mPlayerStatus) {
      case PlayerStatus.INITIALIZED:
        let playStrategy: media.PlaybackStrategy = {
          preferredWidth: 1,
          preferredHeight: 2,
          preferredBufferDuration: 5,
          preferredHdr: false
        };
        this.avPlayer?.setPlaybackStrategy(playStrategy)
        this.avPlayer?.prepare(); // 初始化完成，进入准备状态
        break;
      case PlayerStatus.PREPARED:
        // 在这里注册播控中心
        this.registerAVSession({
          onSuccess: () => { // 播控中心注册成功
            this.startPlay()
          },
          onError: (error: BusinessError | string) => {
            UiUtils.toast("播控中心注册失败")
            this.startPlay()
          }
        })
        break;
      case PlayerStatus.COMPLETED:
        this.nextEpisode()
        break;
      default:

        break;
    }
  }

  // 开始播放
  startPlay() {
    if (this.mSeekRecordTime > 0) {
      this.avPlayer?.seek(this.mSeekRecordTime);
      this.avPlayer?.play(); // 准备完成
    } else {
      // 设置播放器的初始速度
      if (this.preferencesManager?.has("playSpeed")) {
        this.speed = this.preferencesManager?.get("playSpeed", "1f") as string
      }
      // 定位到上次播放位置
      this.currentTime = 0
      let _playedPercentage = 0
      if (this.mCurrentEpisodeInfo) {
        _playedPercentage = this.mCurrentEpisodeInfo?.UserData?.PlayedPercentage || 0
      } else if (this.mMovieDetail) {
        _playedPercentage = this.mMovieDetail?.UserData?.PlayedPercentage || 0
      }
      if (_playedPercentage > 0) {
        this.currentTime = this.totalTime * _playedPercentage / 100
        this.avPlayer?.seek(this.currentTime);
      }
      this.loadSubTitle()
      this.avPlayer?.play(); // 准备完成
      // 上报开始播放
      doReportPlay(this.playbackInfo as PlaybackResponse, this.itemId || '', this.currentTime)
      // 开始循环上报播放进度
      this.startReportProgress()
    }
    this.mSeekRecordTime = -1
  }

  // 注册播控中心
  registerAVSession(callback?: AvSessionCallback) {
    this.avManager.createAvSession(getContext(this), "flymbyPlayer1", "video",
      this.avManager.createMetadata(this.itemId || '', this.subName || '', this.itemName || '', this.totalTime,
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
                self.avPlayer?.seek(position)
              },
              sessionFastForwardCallback(index?: number) {
                self.fastForward()
              },
              sessionRewindCallback(index?: number) {
                self.backForward()
              }
            })
            // 注册播控中心监听器
            // 先不注册上一首下一首，功能不太灵光
            this.avManager.initAvSessionListener(['play', 'pause', 'stop', 'fastForward', 'rewind', 'seek'])
          }
          callback?.onSuccess()
        },
        onError: (error: BusinessError | string) => {
          callback?.onError(error)
        }
      })
  }

  // 注册avplayer回调函数
  registerAVPlayerCallback(avPlayer: media.AVPlayer) {
    // startRenderFrame首帧渲染回调函数
    avPlayer.on('startRenderFrame', () => {
      console.info(`AVPlayer start render frame`);
    })
    // seek操作结果回调函数
    avPlayer.on('seekDone', (seekDoneTime: number) => {
      this.centerTextShow = false
      this.loadingController.close()
      console.info(`AVPlayer seek succeeded, seek time is ${seekDoneTime}`);
    })
    // 监控影片播放时间,时间间隔是100ms
    avPlayer.on('timeUpdate', (time: number) => {
      this.currentTime = time
      const progressInfo: Record<string, Object> = {
        "position": time,
        "duration": this.totalTime,
      }
      this.avManager.report('progress', progressInfo)
    })
    // 时长返回监听
    avPlayer.on('durationUpdate', (duration: number) => {
      console.info(`AVPlayer duration is ${duration}`);
      this.totalTime = duration
    })
    // 监听视频尺寸变化
    avPlayer.on('videoSizeChange', (width: number, height: number) => {
      console.info(`AVPlayer video size change, width is ${width}, height is ${height}`);
      this.aspRatio = width / height
      this.videoWidth = width
      this.videoHeight = height
      this.autoFixVideoSize()
    })
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用reset接口触发重置流程
    avPlayer.on('error', (err: BusinessError) => {
      Logger.error('avPlayer', "视频播放错误。错误码：" + err.code + "，错误信息：" + err.message);
      if (err.code === 5400103 || err.code === 5400102 || err.code === 5400105) { // 破avplayer,seek经常报错，出现报错后，重新加载
        UiUtils.toast("播放器内部错误。错误码：" + err.code + "，重新启动视频播放。")
        this.play(true)
      } else {
        UiUtils.toast("播放器播放失败。错误码：" + err.code + "，错误信息：" + err.message)
        avPlayer.reset(); // 调用reset重置资源，触发idle状态
      }
    })
    // 字幕监听器
    avPlayer.on('subtitleUpdate', async (info: media.SubtitleInfo) => {
      if (info) {
        let text = (!info.text) ? '' : info.text
        let startTime = (!info.startTime) ? 0 : info.startTime
        let duration = (!info.duration) ? 0 : info.duration
        console.info('subtitleUpdate info: text=' + text + ' startTime=' + startTime + ' duration=' + duration)
      } else {
        console.info('subtitleUpdate info is null')
      }
    })
    // 状态机变化回调函数
    avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          Logger.info('avPlayer', 'AVPlayer state idle called.');
          this.mPlayerStatus = PlayerStatus.IDLE;
          break;
        case 'initialized': // avplayer 设置播放源后触发该状态上报
          console.info('AVPlayer state initialized called.');
          avPlayer.surfaceId = this.surfaceID; // 设置显示画面，当播放的资源为纯音频时无需设置
          this.mPlayerStatus = PlayerStatus.INITIALIZED;
          break;
        case 'prepared': // prepare调用成功后上报该状态机
          console.info('AVPlayer state prepared called.');
          this.mPlayerStatus = PlayerStatus.PREPARED;
          break;
        case 'playing': // play成功调用后触发该状态机上报
          console.info('AVPlayer state playing called.');
          this.mPlayerStatus = PlayerStatus.PLAYING;
          this.avManager.report('play', {})
          break;
        case 'paused': // pause成功调用后触发该状态机上报
          console.info('AVPlayer state paused called.');
          this.mPlayerStatus = PlayerStatus.PAUSED;
          this.avManager.report('pause', {})
          break;
        case 'completed': // 播放结束后触发该状态机上报
          console.info('AVPlayer state completed called.');
          this.mPlayerStatus = PlayerStatus.COMPLETED;
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          console.info('AVPlayer state stopped called.');
          this.mPlayerStatus = PlayerStatus.STOPPED;
          this.avManager.report('pause', {})
          break;
        case 'released':
          console.info('AVPlayer state released called.');
          this.mPlayerStatus = PlayerStatus.RELEASED;
          break;
        default:
          console.info('AVPlayer state unknown called.');
          break;
      }
    })
  }

  // 取消注册avplayer回调函数
  unregisterAVPlayerCallback(avPlayer: media.AVPlayer) {
    avPlayer.off('startRenderFrame');
    avPlayer.off('seekDone');
    avPlayer.off('error');
    avPlayer.off('stateChange');
    avPlayer.off('timeUpdate');
    avPlayer.off('videoSizeChange');
    avPlayer.off('durationUpdate');
    avPlayer.off('subtitleUpdate');
  }

  // 展示控制面板或者刷新控制面板
  showAndRefreshControlPanel() {
    this.controlPanelShowCountDownTime = 8
    Logger.info("showAndRefreshControlPanel")
    clearTimeout(this.controlPanelShowEventId)
    if (this.showControlPanel) {
      this.showControlPanel = false
    } else {
      this.showControlPanel = true
      this.controlPanelShowEventId = setInterval(() => {
        this.controlPanelShowCountDownTime -= 1
        if (this.controlPanelShowCountDownTime <= 0) {
          this.controlPanelShowCountDownTime = 0
          this.showControlPanel = false
          clearInterval(this.controlPanelShowEventId)
          this.controlPanelShowEventId = undefined
        }
      }, 1000)
    }
  }

  // 开始定时轮训上报播放进度
  startReportProgress() {
    let that = this;
    clearInterval(this.reportProgressListener)
    this.reportProgressListener = setInterval(() => {
      if (that.mPlayerStatus === PlayerStatus.PLAYING) {
        doReportProgress(that.playbackInfo as PlaybackResponse, that.itemId || '', that.currentTime, this.mPlayerStatus)
      }
    }, 8 * 1000);
  }

  // 停止定时轮训上报播放进度
  stopReportProgress() {
    clearInterval(this.reportProgressListener)
  }
}

export default Player
