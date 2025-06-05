import { media } from '@kit.MediaKit';
import { mediaquery, router, window } from '@kit.ArkUI';
import UiUtils from '../../utils/UiUtil';
import { MediaSource, MediaStream, PlaybackResponse } from '../../viewmodel/media/PlaybackResponse';
import ResponseResult from '../../api/ResponseResult';
import { MediaRequest } from '../../api/emby/MediaRequest';
import { Common } from '../../api/Common';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';
import { Item } from '../../viewmodel/home/ResumesResponse';
import { Logger } from '@ohos/common';
import StringUtil from '../../utils/StringUtil';
import { ShowsEpisodesRequest } from '../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodesItem, EpisodesResponse } from '../../viewmodel/response/EpisodesResponse';
import to from '../../utils/to';
import { EpisodesRequest } from '../../viewmodel/request/EpisodesRequest';
import { EpisodeDetailResponse } from '../../viewmodel/response/EpisodeDetailResponse';
import { common } from '@kit.AbilityKit';
import {
  IjkMediaPlayer,
  LogUtils,
  OnBufferingUpdateListener,
  OnCompletionListener,
  OnErrorListener,
  OnInfoListener,
  OnPreparedListener,
  OnSeekCompleteListener,
  OnVideoSizeChangedListener
} from '@ohos/ijkplayer';
import LoadingDialogView from '../../view/Dialog/LoadingDialogView';
import { PreferencesManager } from '../../utils/PreferencesManager';
import { WidthHeightData } from '../../viewmodel/common/WidthHeightData';
import { PlayerParam } from '../../viewmodel/navigation-param/PlayerParam';
import { PlayerStatus } from './model';
import { calculatePlayerSize } from './util';
import { CalculatePlayerSizeParam } from './model/CalculatePlayerSizeData';
import { ControlPanelView } from "./component/ControlPanelView";
import { SubTitleViewController } from './component/SubTitleView';
import { SubTitleData } from '../../viewmodel/media/SubTitleData';
import { NetSpeedManager } from './manager/NetSpeedManager';
import { InfoShowView } from './component/InfoShowView';
import { doReportPlay, doReportProgress, doReportStop } from './ReportUtil';
import { Global } from '../../constants/Global';

let updateProgressTimer: number = 0;
let PROGRESS_MAX_VALUE: number = 100;

//单例模式
let mIjkMediaPlayer = IjkMediaPlayer.getInstance();

@Builder
export function IjkPlayerBuilder(name: string, playerParam: PlayerParam) {
  IjkPlayer({ param: playerParam })
}

@Component
export struct IjkPlayer {

  build() {
    NavDestination() {
      Stack() {
        XComponent({
          id: 'xcomponentId',
          type: 'surface',
          libraryname: 'ijkplayer_napi',
          controller: this.xComController
        }).onLoad((event?: object) => {
          this.surfaceID = this.xComController.getXComponentSurfaceId()
          if (!!event) {
            this.mContext = event
          }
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
        ControlPanelView({
          canLast: this.mCanLast,
          canNext: this.mCanNext,
          subtitleTracks: this.mSubTitleList,
          currentSubTitleIndex: this.mCurrentSubTitleIndex,
          speed: this.speed,
          currentTime: this.currentTime,
          totalTime: this.totalTime,
          playing: this.mPlayStatus === PlayerStatus.PLAYING,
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
            mIjkMediaPlayer?.seekTo(value + "")
            this.centerTextShow = false
          },
          onSliding: value => {
            this.centerTextShow = true
            this.centerText = StringUtil.number2time(value) + "/" + StringUtil.number2time(this.totalTime)
            this.controlPanelShowCountDownTime = 8
          },
          pause: (): void => this.pause(),
          play: (): void => this.startPlayOrResumePlay(),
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
    .onWillAppear(() => {
      this.onWillAppear()
    })
    .onAppear(() => {
      this.onThisAppear()
    })
    .onWillDisappear(() => {
      this.onThisWillDisappear()
    })
    .onDisAppear(() => {
      this.destroyWindowEvent()
    })
  }

  param: PlayerParam = new PlayerParam()
  @Consume('navPathStack') navPathStack: NavPathStack
  @State source: string = 'emby' // 播放源 emby or onlyPlay
  @State playerType: string = 'ijkPlayer' // 播放器类型 ijkPlayer
  @State mContext: object | undefined = undefined
  private preferencesManager?: PreferencesManager
  xComController: XComponentController = new XComponentController()
  listener: mediaquery.MediaQueryListener | undefined = undefined
  private surfaceID: string = ''; // surfaceID用于播放画面显示，具体的值需要通过Xcomponent接口获取，相关文档链接见上面Xcomponent创建方法
  @State mediaUrl: string | undefined = undefined
  @State videoType: string = 'Series'
  @State itemId: string | undefined = undefined
  @State itemName: string | undefined = undefined
  @State subName: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined // 各集数的信息
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined
  @State mCurrentEpisodeInfo: Item | EpisodesItem | undefined = undefined // 各集数的信息
  @State @Watch('changeCurrentIndex') mCurrentIndex: number = 0
  @State mCanLast: boolean = false
  @State mCanNext: boolean = false
  @State mEpisodeList: EpisodesItem[] | undefined = undefined
  // 字幕相关
  private mAutoSubTitle: number = 0 // 自动开启中文字幕
  private mSubTitleViewController: SubTitleViewController = new SubTitleViewController()
  @State mLoadingSubTitle: boolean = false // 加载字幕中
  @State @Watch('watchSubTitleListChange') mSubTitleList: MediaStream[] | undefined = undefined // 字幕列表，原始信息
  @State mSubTitleMenuList: MenuElement[] | undefined = undefined // 字幕列表
  @State mSubTitleContent: string | undefined = undefined // 当前字幕内容
  @State mSubTitleContentList: SubTitleData[] | undefined = undefined // 字幕列表
  @State @Watch('watchCurrentSubTitleChange') mCurrentSubTitleIndex: number = -1 // 当前字幕索引,默认-1不使用字幕。
  // 播放信息
  @State playbackInfo: PlaybackResponse | undefined = undefined
  // 是否展示控制器面板
  @State showControlPanel: boolean = false
  seekOverPlay: boolean = false // seek完成后，开始播放
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  controlPanelShowEventId: number | undefined = undefined
  @State @Watch("changeSpeed") speed: string = '1f';
  videoWidth: number = 0
  videoHeight: number = 0
  @State windowWidth: number = 0
  windowHeight: number = 0
  mWindow: window.Window | undefined = undefined
  reportProgressListener: number = 0
  // ijk
  @State mPlayStatus: PlayerStatus = PlayerStatus.INITIALIZED;
  @State mDestroyPage: boolean = false;
  @State progressValue: number = 0;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
  @State slideEnable: boolean = false;
  @State loadingVisible: Visibility = Visibility.None;
  @State replayVisible: Visibility = Visibility.None;
  @State aspRatio: number = 0.5;
  @State oldSeconds: number = 0;
  @State isSeekTo: boolean = false;
  @State isCurrentTime: boolean = false;
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时
  // 网速
  @State currentNetDxSpeed: string = '0KB/s';
  private mNetSpeedManager: NetSpeedManager = new NetSpeedManager()
  // 前一次的流量
  lastRxBytes: number = -1;
  isWatchSpeed: boolean = false
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })

  onWillAppear() {
    this.preferencesManager = new PreferencesManager(getContext())
    // 自动加载字幕初始化
    if (this.preferencesManager?.has("autoSubTitle")) {
      this.mAutoSubTitle = this.preferencesManager?.get("autoSubTitle", 0) as number
    }
    if (this.preferencesManager?.has("playSpeed")) {
      this.speed = this.preferencesManager?.get("playSpeed", "1f") as string
    }
    this.initWindowEvent()
    this.initSys()

  }

  onThisAppear() {
    this.source = this.param.source || ''
    if (this.source !== 'single') {
      this.init()
    } else {
      this.playOnly()
    }
  }

  onWillDisappear() {

  }

  onShown() {
    this.setOrientation(this.screenMode);
    // 轮训字幕
    this.mSubTitleViewController?.startWatch()
  }

  onHidden() {
    this.mSubTitleViewController?.stopWatch()
  }

  onThisWillDisappear() {
    this.stopReportProgress()
    doReportStop(this.playbackInfo as PlaybackResponse, this.itemId as string, this.currentTime)
    if (this.playerType === 'ijkPlayer') {
      this.stop()
    }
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
    this.itemId = this.param.itemId
    this.itemName = this.param.itemName
    // 电影与剧集判断
    this.videoType = this.param.videoType || ''
    if (this.videoType === 'Series' || this.videoType === 'Episode') {
      const data = await to(this.doGetCurrentEpDetail()).finally(() => {
      })
      if (data.error !== null) {
        UiUtils.toast("获取当前集数详情失败")
        return
      }
      this.mEpisodeDetail = data.result as EpisodeDetailResponse
      this.seasonId = this.mEpisodeDetail?.SeasonId
      const data2 = await to(this.doGetShowsEpisodes()).finally(() => {
      })
      if (data2.error !== null) {
        UiUtils.toast("获取剧集集数失败")
        return
      }
      this.mEpisodesInfo = data2.result as EpisodesResponse
      this.mCurrentEpisodeInfo = this.mEpisodesInfo?.Items?.find(ele => ele.Id === this.itemId) as Item
      this.itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      this.subName = this.mCurrentEpisodeInfo?.Name
      if (this.mCurrentEpisodeInfo) {
        const _playInfo = await this.getPlaybackInfo()
        // 设置当前的字幕列表
        this.mSubTitleList = _playInfo?.MediaSources?.[0].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
      }
    } else if (this.videoType === 'list') {
      this.mEpisodeList = this.param.items
      this.mCurrentIndex = this.param.currentIndex || 0 // 触发watch
    } else {
      const data = await to(this.doGetCurrentEpDetail()).finally(() => {
      })
      if (data.error !== null) {
        UiUtils.toast("获取当前集数详情失败")
        return
      }
      this.mEpisodeDetail = data.result as EpisodeDetailResponse
      this.itemName = this.mEpisodeDetail?.Name
      const _playInfo = await this.getPlaybackInfo()
      // 设置当前的字幕列表
      this.mSubTitleList = _playInfo?.MediaSources?.[0].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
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
    if (this.mPlayStatus === PlayerStatus.PLAYING || this.mPlayStatus === PlayerStatus.PAUSED ||
      this.mPlayStatus === PlayerStatus.INITIALIZED) {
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

  // 切换集数
  async changeCurrentIndex() {
    if (this.mCurrentIndex > 0) {
      this.mCurrentEpisodeInfo = this.mEpisodeList?.find(ele => ele.IndexNumber === this.mCurrentIndex) as EpisodesItem
      this.itemId = this.mCurrentEpisodeInfo?.Id
      this.itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      this.subName = this.mCurrentEpisodeInfo?.Name
      UiUtils.toast('开始播放:' + this.itemName + " - " + this.subName)
      if (this.mCurrentEpisodeInfo) {
        const _playInfo = await this.getPlaybackInfo()
        // 设置当前的字幕列表
        this.mSubTitleList = _playInfo?.MediaSources?.[0].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
      }
      // 刷新上一集按钮状态
      this.changeLastButtonStatue()
      // 刷新下一集按钮状态
      this.changeNextButtonStatue()
    }
  }

  playOnly() {
    this.mediaUrl = this.param.mediaUrl
    this.itemName = this.param.itemName
    this.startPlayOrResumePlay()
  }

  // 获取集数信息
  async doGetShowsEpisodes() {
    const params: ShowsEpisodesRequest = {
      UserId: Common.getUserId(),
      SeasonId: this.seasonId || '',
      EnableUserData: 'true'
    }
    const response: ResponseResult = await MediaRequest.getShowsEpisodes(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      return
    }
    return response?.data as EpisodesResponse
  }

  // 获取当前集数详情
  async doGetCurrentEpDetail() {
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.itemId || ''
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取当前集数详情失败")
      return Error("获取当前集数详情失败")
    }
    return response?.data as EpisodeDetailResponse
  }

  // 获取播放信息
  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.postPlaybackInfo(this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return null
    }
    this.playbackInfo = response.data as PlaybackResponse
    if (this.playbackInfo?.MediaSources?.length > 0) {
      const firstMediaSource: MediaSource = this.playbackInfo.MediaSources[0]
      const playUrlParam: PlayUrlParams = {
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        api_key: Global.currentServerInfo?.accessToken,
        MediaSourceId: firstMediaSource.Id,
        ItemId: this.itemId,
        DeviceId: Common.embyDeviceId,
        Container: firstMediaSource.Container
      }
      this.mediaUrl = MediaRequest.getPlayUrl(playUrlParam)
      // this.setPlayUrl()
      this.startPlayOrResumePlay(true)
    } else {
      UiUtils.toast("无可播放资源")
    }
    return this.playbackInfo
  }

  // 开始定时轮训上报播放进度
  startReportProgress() {
    let that = this;
    clearInterval(this.reportProgressListener)
    this.reportProgressListener = setInterval(() => {
      if (that.mPlayStatus === PlayerStatus.PLAYING) {
        doReportProgress(that.playbackInfo as PlaybackResponse, that.itemId as string, that.currentTime, that.mPlayStatus)
      }
    }, 8 * 1000);
  }

  stopReportProgress() {
    clearInterval(this.reportProgressListener)
  }

  destroyWindowEvent() {
    window.getLastWindow(getContext(this)).then(window => {
      window.off("windowSizeChange")
    })
  }

  // 横竖屏转换
  changeScreenMode() {
    if (this.screenMode === window.Orientation.USER_ROTATION_LANDSCAPE) {
      this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
    } else if (this.screenMode === window.Orientation.USER_ROTATION_PORTRAIT) {
      this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
    }
  }

  // 设置播放速度
  changeSpeed() {
    mIjkMediaPlayer.setSpeed(this.speed)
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

  refreshControlPanelCountDownTime() {
    this.controlPanelShowCountDownTime = 8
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

  // 播放与暂停 或者 重置后播放其他内容
  private startPlayOrResumePlay(reset = false) {
    this.mDestroyPage = false;
    if (reset) {
      this.stopReportProgress()
      doReportStop(this.playbackInfo as PlaybackResponse, this.itemId as string, this.currentTime)
      if (this.playerType === 'ijkPlayer') {
        this.stop()
      }
      this.mPlayStatus = PlayerStatus.INITIALIZED;
      this.loadSubTitle()
    }
    console.log("startPlayOrResumePlay start mPlayStatus:" + this.mPlayStatus)
    if (this.mPlayStatus == PlayerStatus.INITIALIZED) {
      this.stopProgressTask();
      this.startProgressTask();
      this.play();
    }
    if (this.mPlayStatus == PlayerStatus.PAUSED) {
      mIjkMediaPlayer.start();
      this.setProgress()
    }
    this.mPlayStatus = PlayerStatus.PLAYING;
  }

  private startProgressTask() {
    let that = this;
    updateProgressTimer = setInterval(() => {
      console.log("startProgressTask");
      if (!that.mDestroyPage) {
        that.setProgress();
      }
    }, 300);
  }

  private stopProgressTask() {
    console.log("stopProgressTask");
    clearInterval(updateProgressTimer);
  }

  private setProgress() {
    let position = mIjkMediaPlayer.getCurrentPosition();
    let duration = mIjkMediaPlayer.getDuration();
    let pos = 0;
    if (duration > 0) {
      this.slideEnable = true;
      let curPercent = position / duration;
      pos = curPercent * 100;
      this.progressValue = pos;
    }
    console.log("setProgress position:" + position + ",duration:" + duration + ",progressValue:" + pos);
    this.totalTime = duration;
    if (position > duration) {
      position = duration;
    }
    this.isCurrentTime = true;
    this.currentTime = position;
    this.isCurrentTime = false
  }

  stop() {
    this.mPlayStatus = PlayerStatus.INITIALIZED;
    mIjkMediaPlayer.stop();
    mIjkMediaPlayer.release();
    this.stopProgressTask();
  }

  play() {
    let that = this;
    // 如果播放视频，调用setContext接口，参数1为XComponent回调的context， 可选参数2为XComponent的id属性值
    mIjkMediaPlayer.setContext(this.mContext, "xcomponentId");
    // 如果只播放音频，则调用setAudioId接口，参数为音频对象的id
    // mIjkMediaPlayer.setAudioId('audioIjkId');
    // 设置debug模式
    mIjkMediaPlayer.setDebug(false);
    // 初始化配置
    mIjkMediaPlayer.native_setup();
    // 设置视频源
    mIjkMediaPlayer.setDataSource(this.mediaUrl);
    // 设置视频源http请求头
    // let headers = new Map([
    //   ["user_agent", "Mozilla/5.0 BiliDroid/7.30.0 (bbcallen@gmail.com)"],
    //   ["referer", "https://www.bilibili.com"]
    // ]);
    // mIjkMediaPlayer.setDataSourceHeader(headers);
    // 使用精确寻帧 例如，拖动播放后，会寻找最近的关键帧进行播放，很有可能关键帧的位置不是拖动后的位置，而是较前的位置.可以设置这个参数来解决问题
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "enable-accurate-seek", "1");
    // 预读数据的缓冲区大小
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max-buffer-size", "102400");
    // 停止预读的最小帧数
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "min-frames", "100");
    // 启动预加载
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "start-on-prepared", "1");
    // 设置无缓冲，这是播放器的缓冲区，有数据就播放
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "packet-buffering", "0");
    // 跳帧处理,放CPU处理较慢时，进行跳帧处理，保证播放流程，画面和声音同步
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "framedrop", "5");
    // 最大缓冲cache是3s， 有时候网络波动，会突然在短时间内收到好几秒的数据
    // 因此需要播放器丢包，才不会累积延时
    // 这个和第三个参数packet-buffering无关。
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max_cached_duration", "3000");
    // 无限制收流
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "infbuf", "1");
    // 屏幕常亮
    mIjkMediaPlayer.setScreenOnWhilePlaying(true);
    // 设置超时
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "connect_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "listen_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "addrinfo_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "dns_cache_timeout", "10000000");

    // mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "sync", "audio");  // 同步到音频
    // mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max-fps", '30');  // 设置为30帧/秒
    // 启用 audio-sync 参数可以强制音频同步
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "audio-sync", "1");

    // 开启硬件解码
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "mediacodec_all_videos", "1");

    // 倍速播放
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "soundtouch", "1");
    mIjkMediaPlayer.setSpeed("1f");

    let mOnVideoSizeChangedListener: OnVideoSizeChangedListener = {
      onVideoSizeChanged(width: number, height: number, sar_num: number, sar_den: number) {
        that.aspRatio = width / height;
        LogUtils.getInstance()
          .LOGI("setOnVideoSizeChangedListener-->go:" + width + "," + height + "," + sar_num + "," + sar_den)
        that.videoWidth = width
        that.videoHeight = height
        that.autoFixVideoSize()
      }
    }
    mIjkMediaPlayer.setOnVideoSizeChangedListener(mOnVideoSizeChangedListener);

    let mOnPreparedListener: OnPreparedListener = {
      onPrepared() {
        LogUtils.getInstance().LOGI("setOnPreparedListener-->go");
        // 准备完成，获取视频总时长
        that.totalTime = mIjkMediaPlayer.getDuration();
        // 定位到上次播放位置
        let _playedPercentage = 0
        let _playbackPositionTicks = 0
        if (that.mEpisodeDetail) {
          _playedPercentage = that.mEpisodeDetail?.UserData?.PlayedPercentage || 0
          _playbackPositionTicks = that.mEpisodeDetail?.UserData?.PlaybackPositionTicks || 0
        } else if (that.mCurrentEpisodeInfo) {
          _playedPercentage = that.mCurrentEpisodeInfo?.UserData?.PlayedPercentage || 0
          _playbackPositionTicks = that.mCurrentEpisodeInfo?.UserData?.PlaybackPositionTicks || 0
        }
        if (_playedPercentage > 0) {
          that.currentTime = that.totalTime * _playedPercentage / 100
          mIjkMediaPlayer.seekTo(that.currentTime + "");
        }
        if (that.playbackInfo && that.itemId && that.currentTime) {
          // 报告开始播放
          doReportPlay(that.playbackInfo, that.itemId, that.currentTime)
        }
        // 开始循环上报播放进度
        that.startReportProgress()
        // 播放之前先设置下速度
        that.changeSpeed()
      }
    }
    mIjkMediaPlayer.setOnPreparedListener(mOnPreparedListener);

    let mOnCompletionListener: OnCompletionListener = {
      onCompletion() {
        LogUtils.getInstance().LOGI("OnCompletionListener-->go")
        that.currentTime = mIjkMediaPlayer.getDuration();
        that.progressValue = PROGRESS_MAX_VALUE;
        that.stop()
        that.nextEpisode()
      }
    }
    mIjkMediaPlayer.setOnCompletionListener(mOnCompletionListener);

    let mOnBufferingUpdateListener: OnBufferingUpdateListener = {
      onBufferingUpdate(percent: number) {
        Logger.info("OnBufferingUpdateListener:", percent + "")
      }
    }
    mIjkMediaPlayer.setOnBufferingUpdateListener(mOnBufferingUpdateListener);

    let mOnSeekCompleteListener: OnSeekCompleteListener = {
      onSeekComplete() {
        Logger.info("OnSeekCompleteListener-->go", "")
        // that.startPlayOrResumePlay();
        // 速度太快了 加个延迟
        setTimeout(() => {
          that.centerTextShow = false
          that.centerText = ""
        }, 500)
      }
    }
    mIjkMediaPlayer.setOnSeekCompleteListener(mOnSeekCompleteListener);

    let mOnInfoListener: OnInfoListener = {
      onInfo(what: number, extra: number) {
        Logger.info("OnInfoListener-->go:", what + "===" + extra)
      }
    }
    mIjkMediaPlayer.setOnInfoListener(mOnInfoListener);

    let mOnErrorListener: OnErrorListener = {
      onError(what: number, extra: number) {
        Logger.warn("OnErrorListener-->go:", what + "===" + extra)
        UiUtils.toast("亲，视频播放异常，系统开小差咯");
      }
    }
    mIjkMediaPlayer.setOnErrorListener(mOnErrorListener);

    mIjkMediaPlayer.setMessageListener();
    mIjkMediaPlayer.prepareAsync()

    mIjkMediaPlayer.start()
  }

  pause() {
    if (mIjkMediaPlayer?.isPlaying()) {
      mIjkMediaPlayer?.pause()
      this.mPlayStatus = PlayerStatus.PAUSED;
    }
  }

  fastForward(seekTime: number = 30 * 1000) {
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 30 * 1000
    }
    let _seekTimeText = _seekTime / 1000
    this.centerText = ">> " + _seekTimeText
    this.centerTextShow = true
    mIjkMediaPlayer?.seekTo((mIjkMediaPlayer.getCurrentPosition() + _seekTime).toString())
  }

  backForward(seekTime: number = 15 * 1000) {
    let _seekTime = seekTime
    if (_seekTime < 0) {
      _seekTime = 15 * 1000
    }
    let _seekTimeText = _seekTime / 1000
    this.centerText = "<< " + _seekTimeText
    this.centerTextShow = true
    mIjkMediaPlayer?.seekTo((mIjkMediaPlayer.getCurrentPosition() - _seekTime).toString())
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
    // 根据this.mCurrentIndex找到下一个集数
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const episodeListLength = this.mEpisodeList?.length || 0
    if (currentIndex >= 0 && currentIndex < episodeListLength - 1) {
      this.mCurrentIndex = (this.mEpisodeList && this.mEpisodeList[currentIndex + 1].IndexNumber) || 0
    } else {
      UiUtils.toast("已经是最后一集")
    }
  }
}
