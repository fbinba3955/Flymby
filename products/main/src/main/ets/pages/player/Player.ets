import { media } from '@kit.MediaKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { mediaquery, router, window } from '@kit.ArkUI';
import { ScreenUtil } from '../../utils/ScreenUtil';
import { ScreenWidthHeightData } from '../../viewmodel/common/ScreenWidthHeightData';
import UiUtils from '../../utils/UiUtil';
import { MediaSource, PlaybackResponse } from '../../viewmodel/media/PlaybackResponse';
import ResponseResult from '../../api/ResponseResult';
import { MediaRequest } from '../../api/emby/MediaRequest';
import { Common } from '../../api/Common';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';
import { Item } from '../../viewmodel/home/ResumesResponse';
import { Logger } from '@ohos/common';
import StringUtil from '../../utils/StringUtil';
import { ShowsEpisodesRequest } from '../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodesResponse } from '../../viewmodel/response/EpisodesResponse';
import to from '../../utils/to';
import { EpisodesRequest } from '../../viewmodel/request/EpisodesRequest';
import { EpisodeDetailResponse } from '../../viewmodel/response/EpisodeDetailResponse';
import { common } from '@kit.AbilityKit';

// 横竖屏
enum ScreenMode {
  Portrait,
  Landscape
}

@Builder
export function PlayerBuilder(name: string, param: Object) {
  Player({ param: param as Record<string, Object> })
}

@Component
struct Player {
  param: Record<string, Object> = {}
  @Consume('navPathStack') navPathStack: NavPathStack;
  xComController: XComponentController = new XComponentController()
  listener: mediaquery.MediaQueryListener | undefined = undefined
  private surfaceID: string = ''; // surfaceID用于播放画面显示，具体的值需要通过Xcomponent接口获取，相关文档链接见上面Xcomponent创建方法
  avPlayer: media.AVPlayer | undefined = undefined
  @State mediaUrl: string | undefined = undefined
  @State itemId: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined // 各集数的信息
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined
  @State mCurrentEpisodeInfo: Item | undefined = undefined // 各集数的信息
  @State mCurrentIndex: number = 0
  // 播放信息
  @State playbackInfo: PlaybackResponse | undefined = undefined
  // 是否展示控制器面板
  @State showControlPanel: boolean = false
  // 是否在播放
  @State isPlaying: boolean = false;
  // 播放器状态
  @State @Watch("playerStateChange") playerState: string = "";
  @State videoDuring: number = 0; // 视频时长 毫秒
  @State playedDuring: number = 0; // 已播放时长
  seekOverPlay: boolean = false // seek完成后，开始播放
  @State screenMode: ScreenMode = ScreenMode.Portrait // 横竖屏
  controlPanelShowEventId: number | undefined = undefined
  @State @Watch("changeSpeed") speed: string = '1x';
  videoWidth: number = 0
  videoHeight: number = 0
  @State windowWidth: number = 0
  windowHeight: number = 0
  mWindow: window.Window | undefined = undefined

  aboutToAppear(): void {
    this.initWindowEvent()
    this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
    this.init()
  }

  aboutToDisappear(): void {
    this.destroyWindowEvent()
    // 销毁播放器
    if (this.avPlayer) {
      this.avPlayer.release()
    }
    this.mWindow?.setWindowLayoutFullScreen(false)
    UiUtils.changeOrientation(getContext(this), false, window.Orientation.UNSPECIFIED)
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
        this.screenMode = ScreenMode.Landscape
      } else {
        this.screenMode = ScreenMode.Portrait
      }
      this.autoFixVideoSize()
    })
  }

  onPortrait(mediaQueryResult: mediaquery.MediaQueryResult) {
    if (mediaQueryResult.matches) {
      Logger.info("mediaQueryResult.matches", "横屏")
      // do something here
    } else {
      // do something here
      Logger.info("mediaQueryResult.matches", "竖屏")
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

  async init() {
    this.itemId = this.param['itemId'] as string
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
    if (this.mCurrentEpisodeInfo) {
      this.getPlaybackInfo()
    }
  }

  // 获取集数信息
  async doGetShowsEpisodes() {
    const params: ShowsEpisodesRequest = {
      ItemId: this.itemId || '',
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

  destroyWindowEvent() {
    window.getLastWindow(getContext(this)).then(window => {
      window.off("windowSizeChange")
    })
  }

  playerStateChange() {
    if (this.playerState === 'playing') {
      this.isPlaying = true;
    } else if (this.playerState === 'stopped' || this.playerState === 'paused') {
      this.isPlaying = false;
    } else if (this.playerState === 'initialized') { // 设置完播放链接后，进入这个回调
      // 开始准备视频
      this.avPlayer?.prepare()
    } else if (this.playerState === 'prepared') {
      // 如果有resume数据，需要进行seek
      if (this.mCurrentEpisodeInfo) {
        const userData = this.mCurrentEpisodeInfo?.UserData
        if (userData.PlayedPercentage && userData.PlayedPercentage > 0) { // 存在播放进度
          this.videoDuring = this.avPlayer?.duration || 0; // 视频时长，毫秒
          const currentPositionPercent = userData.PlayedPercentage
          const targetTimeMs = this.videoDuring * currentPositionPercent / 100
          this.seekOverPlay = true
          this.seek(targetTimeMs)
          return
        }
      }
      this.play()
    }
  }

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
      this.setPlayUrl()
    } else {
      UiUtils.toast("无可播放资源")
      return
    }
  }

  // 横竖屏转换
  changeScreenMode() {
    if (this.screenMode === ScreenMode.Portrait) {
      this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
    } else if (this.screenMode === ScreenMode.Landscape) {
      this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
    }
  }

  // 设置播放速度
  changeSpeed() {
    if (this.avPlayer) {
      switch (this.speed) {
        case '0.5x':
          this.avPlayer.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_0_50_X)
          break
        case '1x':
          this.avPlayer.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X)
          break
        case '2x':
          this.avPlayer.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_2_00_X)
          break
        default:
          this.avPlayer.setSpeed(media.PlaybackSpeed.SPEED_FORWARD_1_00_X)
          break
      }
    }
  }

  // 展示控制面板或者刷新控制面板
  showAndRefreshControlPanel() {
    Logger.info("showAndRefreshControlPanel");
    // 如果倒计时器在执行中时再次点击，清理原有的倒计时器
    if (this.controlPanelShowEventId) {
      clearTimeout(this.controlPanelShowEventId)
    }
    this.showControlPanel = true
    this.controlPanelShowEventId = setTimeout(() => {
      this.showControlPanel = false
      this.controlPanelShowEventId = undefined
    }, 5000);
  }

  // 重新计算播放器宽高
  autoFixVideoSize() {
    if (StringUtil.isNullStr(this.surfaceID)) {
      return
    }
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
    Logger.info("=========== autoFixVideoSize", screenWidth + ' ' + screenHeight + ' ' + videoWidth + ' ' + videoHeight + ' ' + displayWidth + " " + displayHeight)
    this.xComController.setXComponentSurfaceRect({ surfaceWidth: displayWidth, surfaceHeight: displayHeight });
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
      if (this.seekOverPlay) {
        this.avPlayer?.play()
        this.seekOverPlay = false
      }
    })
    // 当前时间回调
    avPlayer.on('timeUpdate', (upTime: number) => {
      this.playedDuring = upTime
    })
    // 设置调速完成
    avPlayer.on('speedDone', () => {

    })
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用reset接口触发重置流程
    avPlayer.on('error', (err: BusinessError) => {
      console.error(`Invoke avPlayer failed, code is ${err.code}, message is ${err.message}`);
      UiUtils.toast(`视频播放失败:ode is ${err.code}, message is ${err.message}`)
      avPlayer.reset(); // 调用reset重置资源，触发idle状态
    })
    avPlayer.on('videoSizeChange', (width: number, height: number) => {
      Logger.info("videoSizeChange", width + '', height + '')
      // 获取当前屏幕尺寸
      const whData = ScreenUtil.getScreenSize() as ScreenWidthHeightData
      if (whData.error) {
        UiUtils.toast(whData.error)
      } else {
        // 计算视频展示区域
        const screenWidth = whData.width
        const screenHeight = whData.height
        const videoWidth = width
        const videoHeight = height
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
        console.log(screenWidth + '', screenHeight + '', videoWidth + '', videoHeight + '', displayWidth + '',
          displayHeight + '')
        this.xComController.setXComponentSurfaceRect({ surfaceWidth: displayWidth, surfaceHeight: displayHeight });
      }
    });
    // 状态机变化回调函数
    avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      Logger.info("stateChange", state)
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          console.info('AVPlayer state idle called.');
          break;
        case 'initialized': // avplayer 设置播放源后触发该状态上报
          console.info('AVPlayer state initialized called.');
          avPlayer.surfaceId = this.surfaceID; // 设置显示画面，当播放的资源为纯音频时无需设置
          break;
        case 'prepared': // prepare调用成功后上报该状态机
          console.info('AVPlayer state prepared called.');
          break;
        case 'playing': // play成功调用后触发该状态机上报
          console.info('AVPlayer state playing called.');
          break;
        case 'paused': // pause成功调用后触发该状态机上报
          console.info('AVPlayer state paused called.');
          break;
        case 'completed': // 播放结束后触发该状态机上报
          console.info('AVPlayer state completed called.');
          avPlayer.stop(); //调用播放结束接口
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          console.info('AVPlayer state stopped called.');
          avPlayer.reset(); // 调用reset接口初始化avplayer状态
          break;
        case 'released':
          console.info('AVPlayer state released called.');
          break;
        default:
          console.info('AVPlayer state unknown called:' + state);
          break;
      }
      this.playerState = state
    })
  }

  // 播放器当前是可用状态
  // prepared/playing/paused/completed
  isPlayCanSeek() {
    if (this.playerState === 'prepared' || this.playerState === 'playing' ||
      this.playerState === 'paused' || this.playerState === 'completed') {
      return true
    } else {
      return false
    }
  }

  // 设置播放用的url，会触发播放器initialized回调
  async setPlayUrl() {
    if (StringUtil.isNullStr(this.mediaUrl)) {
      UiUtils.toast("没有视频地址")
      return;
    }
    if (this.avPlayer) {
      this.avPlayer.reset().then(() => {
        if (this.avPlayer) {
          this.avPlayer.url = this.mediaUrl
        }
      }).catch(() => {
        UiUtils.toast("加载播放地址异常")
      })
    } else {
      // 创建avPlayer实例对象
      this.avPlayer = await media.createAVPlayer();
      this.setAVPlayerCallback(this.avPlayer)
      // 设置媒体来源和播放策略
      this.avPlayer.url = this.mediaUrl
    }
  }

  pause() {
    if (this.avPlayer) {
      this.avPlayer.pause()
    }
  }

  play() {
    if (this.avPlayer && !this.isPlaying) {
      this.avPlayer.play()
    }
  }

  // 快进
  // 默认30s
  fastForward(second = 30) {
    this.seek(this.playedDuring + (second * 1000))
  }

  // 快退
  // 默认10s
  backForward(second = 10) {
    if (this.playedDuring > second * 1000) {
      this.seek(this.playedDuring - second * 1000)
    } else {
      this.seek(1)
    }
  }

  // 跳转
  seek(timeMs: number) {
    if (!this.isPlayCanSeek()) {
      UiUtils.toast("当前无法seek")
      return
    }
    if (this.avPlayer) {
      this.avPlayer.seek(timeMs)
    }
  }

  @Builder
  controlPanelView() {
    RelativeContainer() {
      // 底部控制条
      Stack() {
        Column()
          .width("90%")
          .height("100%")
          .backgroundColor($r('app.color.background_dark'))
          .opacity(0.1)
          .borderRadius("10vp")
        Column() {
          Row() {
            Row() {
              Image($r('app.media.ic_player_fast_rewind'))
                .controlLeftImageStyle()
                .onClick(() => this.backForward())
              Image($r('app.media.ic_player_last'))
                .controlLeftImageStyle()
              if (this.isPlaying) {
                Image($r('app.media.ic_player_pause'))
                  .controlLeftImageStyle()
                  .onClick(() => this.pause())
              } else {
                Image($r('app.media.ic_player_play'))
                  .controlLeftImageStyle()
                  .onClick(() => this.play())
              }
              Image($r('app.media.ic_player_next'))
                .controlLeftImageStyle()
              Image($r('app.media.ic_player_fast_forward'))
                .controlLeftImageStyle()
                .onClick(() => this.fastForward())
            }

            Row() {
              Text(this.speed)
                .fontSize("12fp")
                .margin({ left: "20vp" })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
                .fontColor($r('app.color.text_light'))
                .bindMenu([
                  {
                    value: '0.5x',
                    action: () => {
                      this.speed = '0.5x'
                    }
                  },
                  {
                    value: '1x',
                    action: () => {
                      this.speed = '1x'
                    }
                  },
                  {
                    value: '2x',
                    action: () => {
                      this.speed = '2x'
                    }
                  },
                ])
              Image($r('app.media.ic_screen_switch'))
                .controlRightImageStyle()
                .onClick(() => {
                  this.changeScreenMode()
                })
            }
            .alignItems(VerticalAlign.Center)
            .justifyContent(FlexAlign.End)
            .layoutWeight(1)
          }
          .width("100%")
          .padding({ left: "10vp", right: "10vp" })
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: "25vp" })

          Row() {
            Text(StringUtil.number2time(this.playedDuring))
              .fontSize("10vp")
              .fontColor($r("app.color.text_light"))
            Progress({ value: this.playedDuring, total: this.videoDuring || 100, type: ProgressType.Linear })
              .style({ strokeWidth: 3, enableSmoothEffect: false })
              .margin({ left: "10vp", right: "10vp" })
              .layoutWeight(1)
            Text(StringUtil.number2time(this.videoDuring))
              .fontSize("10vp")
              .fontColor($r("app.color.text_light"))
          }
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Center)
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .padding({ left: "20vp", right: "20vp" })
        .width("90%")
        .height("100%")
      }
      .alignRules({
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
      })
      .height("100vp")
      .width("100%")
      .margin({ bottom: "50vp" })
    }.width("100%").height("100%")
    .onClick(() => {
      this.showAndRefreshControlPanel()
    })
  }

  build() {
    NavDestination() {
      Stack() {
        XComponent({
          id: 'videoXComponent',
          type: 'surface',
          controller: this.xComController
        })
          .onLoad(async () => {
            this.xComController.setXComponentSurfaceRect({ surfaceWidth: 0, surfaceHeight: 0 }); // 设置的长宽不是最终的
            this.surfaceID = this.xComController.getXComponentSurfaceId()
          })
          .onClick(() => {
            Logger.info("click player");
            this.showAndRefreshControlPanel()
          })
        if (this.showControlPanel) {
          this.controlPanelView()
        }
      }
      .width("100%")
      .height("100%")
      .backgroundColor($r('app.color.background_dark'))
    }.hideTitleBar(true)
    .onWillAppear(() => {
      this.listener = mediaquery.matchMediaSync('(orientation: landscape)'); // 监听横屏事件
      this.listener?.on('change', this.onPortrait) // 注册回调
    })
    .onWillDisappear(() => {
      this.listener?.off('change', this.onPortrait) // 取消注册回调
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
