import { PlayerParam } from "../../viewmodel/navigation-param/PlayerParam";
import { media } from "@kit.MediaKit";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import LoadingDialogView from "../../view/Dialog/LoadingDialogView";
import { statistics } from "@kit.NetworkKit";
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

let updateProgressTimer: number = 0;
let PROGRESS_MAX_VALUE: number = 100;

// 播放器状态
enum PlayerStatus {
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


@Builder
export function PlayerBuilder(name: string, playerParam: PlayerParam) {
  Player({ param: playerParam })
}

@Component
struct Player {
  build() {
    NavDestination() {
      Stack() {
        XComponent({
          id: 'videoXComponent',
          type: 'surface',
          controller: this.xComController
        })
          .onLoad(async () => {
            this.surfaceID = this.xComController.getXComponentSurfaceId()
            this.xComController.setXComponentSurfaceRect({ surfaceWidth: 0, surfaceHeight: 0 }); // 设置的长宽不是最终的
          })
          .onClick(() => {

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
  // 播放器相关
  private avPlayer: media.AVPlayer | undefined = undefined
  xComController: XComponentController = new XComponentController()
  private surfaceID: string = ''
  @State @Watch('watchPlayStatusChange') mPlayerStatus: PlayerStatus = PlayerStatus.IDLE
  // 播放内容相关
  @State mediaUrl: string | undefined = undefined
  @State videoType: string = 'Series'
  @State itemId: string | undefined = undefined
  @State itemName: string | undefined = undefined
  @State subName: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodeList: EpisodesItem[] | undefined = undefined
  @State mCurrentEpisodeInfo: Item | EpisodesItem | undefined = undefined // 各集数的信息
  @State @Watch('watchCurrentIndexChange') mCurrentIndex: number = 0
  @State playbackInfo: PlaybackResponse | undefined = undefined // 播放信息
  // 页面相关
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时
  @State currentNetDxSpeed: string = '0KB/s'; // 网速
  // 前一次的流量
  lastRxBytes: number = -1;
  isWatchSpeed: boolean = false
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })
  // 控制相关
  @State @Watch("watchSpeedChange") speed: string = '1f';
  @State mCanLast: boolean = false
  @State mCanNext: boolean = false
  @State showControlPanel: boolean = false
  @State mDestroyPage: boolean = false;
  private playToSeek: boolean = true; // 播放开始，seek到指定位置
  // 尺寸相关
  videoWidth: number = 0
  videoHeight: number = 0
  @State windowWidth: number = 0
  windowHeight: number = 0
  mWindow: window.Window | undefined = undefined

  // -------- 逻辑内容 ---------

  onWillAppear() {
    this.initWindowEvent()
    this.init()
  }

  onWillDisappear() {
    this.avPlayer?.release()
    this.avPlayer = undefined
  }

  onShown() {
    this.setOrientation(this.screenMode);
  }

  onHidden() {

  }

  init() {
    this.videoType = this.param.videoType || ''
    if (this.videoType === 'list') { // 播放列表
      this.mEpisodeList = this.param.items

    } else if (this.videoType === 'single') { // 单视频
      this.mediaUrl = this.param.mediaUrl
    }
  }

  showLoadingWithSpeed() {
    this.loadingController.open()
    this.isWatchSpeed = true
  }

  hideLoadingWithSpeed() {
    this.isWatchSpeed = false
    this.loadingController.close()
  }

  // 开始监控网速
  async startWatchSpeed() {
    statistics.getAllRxBytes((error: BusinessError, stats: number) => {
      Logger.info("startWatchSpeed" + " - getUidRxBytes stats:" + stats + " error:" + error?.code)
      if (!error) {
        if (this.lastRxBytes >= 0) {
          this.currentNetDxSpeed = StringUtil.formatSpeed(stats - this.lastRxBytes)
          Logger.info("currentNetSpeed:" + this.currentNetDxSpeed)
        }
        this.lastRxBytes = stats
      }
    })
    setTimeout(() => {
      this.startWatchSpeed()
    }, 1000)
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

  // 设置播放速度
  watchSpeedChange() {

  }

  watchCurrentIndexChange() {
    if (this.mCurrentIndex > 0) {
      this.mCurrentEpisodeInfo = this.mEpisodeList?.find(ele => ele.IndexNumber === this.mCurrentIndex) as EpisodesItem
      this.itemId = this.mCurrentEpisodeInfo?.Id
      this.itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      this.subName = this.mCurrentEpisodeInfo?.Name
      UiUtils.toast('开始播放:' + this.itemName + " - " + this.subName)
      if (this.mCurrentEpisodeInfo) {
        this.getPlaybackInfo()
      }
      // 刷新上一集按钮状态
      this.changeLastButtonStatue()
      // 刷新下一集按钮状态
      this.changeNextButtonStatue()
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
    // 计算视频展示区域
    const screenWidth = this.windowWidth
    const screenHeight = this.windowHeight
    const videoWidth = this.videoWidth
    const videoHeight = this.videoHeight
    // 计算视频的宽高比
    const videoAspectRatio = videoWidth / videoHeight;

    // 根据屏幕宽高比和视频宽高比，确定展示组件的宽高
    let displayWidth: number, displayHeight: number;

    // 屏幕宽高比大于视频宽高比时，以屏幕高度为基准计算宽度
    if (screenWidth / screenHeight > videoAspectRatio) {
      displayHeight = screenHeight;
      displayWidth = screenHeight * videoAspectRatio;
    } else {
      // 屏幕宽高比小于视频宽高比时，以屏幕宽度为基准计算高度
      displayWidth = screenWidth;
      displayHeight = screenWidth / videoAspectRatio;
    }
    Logger.info("=========== autoFixVideoSize",
      screenWidth + ' ' + screenHeight + ' ' + videoWidth + ' ' + videoHeight + ' ' + displayWidth + " " +
        displayHeight)
    this.xComController.setXComponentSurfaceRect({ surfaceWidth: displayWidth, surfaceHeight: displayHeight });
    // this.xComController.setXComponentSurfaceRect({ surfaceWidth: 1600, surfaceHeight: 900 });
  }

  // 获取播放信息
  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.getPlaybackInfo(this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return
    }
    this.playbackInfo = response.data as PlaybackResponse
    if (this.playbackInfo?.MediaSources?.length > 0) {
      const firstMediaSource: MediaSource = this.playbackInfo.MediaSources[0]
      const playUrlParam: PlayUrlParams = {
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        api_key: Common.embyAccessToken,
        MediaSourceId: firstMediaSource.Id,
        ItemId: this.itemId,
        DeviceId: Common.embyDeviceId,
        Container: firstMediaSource.Container
      }
      this.mediaUrl = MediaRequest.getPlayUrl(playUrlParam)
      console.log("============= getPlaybackInfo", this.playbackInfo, this.mediaUrl)
      this.play(true)
    } else {
      UiUtils.toast("无可播放资源")
      return
    }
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

  async play(reset = false) {
    if (!this.avPlayer) {
      // 创建avPlayer实例对象
      this.avPlayer = await media.createAVPlayer();
    }
    if (reset) {
      // 重置资源，AVPlayer重新进入idle状态，允许更换资源url。
      this.avPlayer.reset()
    }
    let mediaSource: media.MediaSource = media.createMediaSourceWithUrl(this.mediaUrl);
    let playbackStrategy: media.PlaybackStrategy = {
      preferredWidth: 1,
      preferredHeight: 2,
      preferredBufferDuration: 3,
      preferredHdr: false
    };
    // 设置媒体来源和播放策略
    this.avPlayer.setMediaSource(mediaSource, playbackStrategy);
  }

  // 监控播放器状态变化
  watchPlayStatusChange() {
    switch (this.mPlayerStatus) {
      case PlayerStatus.INITIALIZED:
        this.avPlayer?.prepare(); // 初始化完成，进入准备状态
        break;
      case PlayerStatus.PREPARED:
        this.avPlayer?.play(); // 准备完成，进入播放状态
        break;

      case PlayerStatus.PREPARED:

        break;
      default:

        break;
    }
  }

  // 注册avplayer回调函数
  setAVPlayerCallback(avPlayer: media.AVPlayer) {
    // startRenderFrame首帧渲染回调函数
    avPlayer.on('startRenderFrame', () => {
      console.info(`AVPlayer start render frame`);
    })
    // seek操作结果回调函数
    avPlayer.on('seekDone', (seekDoneTime: number) => {
      console.info(`AVPlayer seek succeeded, seek time is ${seekDoneTime}`);

    })
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用reset接口触发重置流程
    avPlayer.on('error', (err: BusinessError) => {
      UiUtils.toast("视频播放失败。错误码：" + err.code + "，错误信息：" + err.message)
      avPlayer.reset(); // 调用reset重置资源，触发idle状态
    })
    // 状态机变化回调函数
    avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          console.info('AVPlayer state idle called.');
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
          break;
        case 'paused': // pause成功调用后触发该状态机上报
          console.info('AVPlayer state paused called.');
          this.mPlayerStatus = PlayerStatus.PAUSED;
          break;
        case 'completed': // 播放结束后触发该状态机上报
          console.info('AVPlayer state completed called.');
          this.mPlayerStatus = PlayerStatus.COMPLETED;
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          console.info('AVPlayer state stopped called.');
          this.mPlayerStatus = PlayerStatus.STOPPED;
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
}

export default Player

@Extend(Image)
function controlLeftImageStyle() {
  .height("12vp")
  // .width("12vp")
  .objectFit(ImageFit.Cover)
  .margin({ right: "20vp" })
  .clickEffect({
    scale: 0.5,
    level: ClickEffectLevel.LIGHT
  })
}

@Extend(Image)
function controlRightImageStyle() {
  .height("12vp")
  .width("12vp")
  .objectFit(ImageFit.Cover)
  .margin({ left: "20vp" })
  .clickEffect({
    scale: 0.5,
    level: ClickEffectLevel.LIGHT
  })
}
