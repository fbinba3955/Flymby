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
import { PreferencesManager } from "../../utils/PreferencesManager";
import { MediaStream } from "../../viewmodel/response/EpisodeDetailResponse";
import { SubTitleData } from "../../viewmodel/media/SubTitleData";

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
  //控制条层
  @Builder
  controlPanelView() {
    RelativeContainer() {
      // 底部控制条
      Stack() {
        Column()
          .width("90%")
          .height("100%")
          .backgroundColor($r('app.color.background_dark'))
          .opacity(0.6)
          .borderRadius("10vp")
        Column() {
          Row() {
            Row() {
              if (this.mCanLast) {
                SymbolGlyph($r('sys.symbol.backward_end_fill'))
                  .fontSize(24)
                  .fontColor([$r('app.color.text_light')])
                  .margin({ right: 30 })
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.lastEpisode()
                  })
              }
              if (this.mCanNext) {
                SymbolGlyph($r('sys.symbol.forward_end_fill'))
                  .fontColor([$r('app.color.text_light')])
                  .fontSize(24)
                  .margin({ right: 30 })
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.nextEpisode()
                  })
              }
            }

            Row() {
              if (this.mSubTitleList && this.mSubTitleList.length > 0) {
                SymbolGlyph($r('sys.symbol.textformat_size_square'))
                  .fontSize(24)
                  .margin({ right: 30 })
                  .fontColor([$r('app.color.text_light')])
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .bindMenu(this.SubTitleMenuBuilder())
              }

              Text(this.speed.replace("f", "x"))
                .fontSize(22)
                .margin({ right: 30 })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
                .fontColor($r('app.color.text_light'))
                .bindMenu([
                  {
                    value: '1x',
                    action: () => {
                      this.speed = '1f'
                    }
                  },
                  {
                    value: '1.25x',
                    action: () => {
                      this.speed = '1.25f'
                    }
                  },
                  {
                    value: '1.5x',
                    action: () => {
                      this.speed = '1.5f'
                    }
                  },
                  {
                    value: '2x',
                    action: () => {
                      this.speed = '2f'
                    }
                  }
                ])
              SymbolGlyph($r('sys.symbol.rotate_left'))
                .fontSize(24)
                .fontColor([$r('app.color.text_light')])
                .margin({ right: 0 })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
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
          .margin({ bottom: 5 })

          Row() {
            Text(StringUtil.number2time(this.currentTime))
              .fontSize("10vp")
              .fontColor($r("app.color.text_light"))
            Slider({
              value: this.currentTime,
              min: 0,
              max: this.totalTime,
              style: SliderStyle.OutSet
            })
              .blockColor('#191970')
              .trackColor('#ADD8E6')
              .selectedColor('#4169E1')
              .stepColor($r('app.color.main'))
              .stepSize(1)
              .showTips(false)
              .layoutWeight(1)
              .onChange((value: number, mode: SliderChangeMode) => {
                if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) { // 滑动结束与点击
                  this.mSeekRecordTime = value
                  this.loadingController.open()
                  this.avPlayer?.seek(value, media.SeekMode.SEEK_NEXT_SYNC)
                  this.centerTextShow = false
                } else if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) {
                  this.centerTextShow = true
                  this.centerText = StringUtil.number2time(value) + "/" + StringUtil.number2time(this.totalTime)
                  this.controlPanelShowCountDownTime = 8
                }
              })
            Text(StringUtil.number2time(this.totalTime))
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

      // 中间控制
      Row() {
        SymbolGlyph($r('sys.symbol.gobackward_15'))
          .fontSize(50)
          .fontColor([$r('app.color.text_light')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.backForward()
          })
        SymbolGlyph(this.mPlayerStatus === PlayerStatus.PLAYING ? $r('sys.symbol.pause') : $r('sys.symbol.play'))
          .fontSize(50)
          .fontColor([$r('app.color.text_light')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            if (this.mPlayerStatus === PlayerStatus.PLAYING) {
              this.pause()
            } else {
              this.play()
            }
          })
          .margin({ right: 100, left: 100 })
        SymbolGlyph($r('sys.symbol.goforward_30'))
          .fontSize(50)
          .fontColor([$r('app.color.text_light')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.fastForward()
          })
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
        bias: { vertical: 0.5 }
      })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(100)
      .width("70%")

      // 返回按钮
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize(20)
          .fontColor([$r('app.color.text_light')])
          .width(20)
          .height(20)
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.itemName)
            .width("70%")
            .fontSize(13)
            .fontColor($r('app.color.text_light'))
            .margin({ left: 10 })
          if (this.subName) {
            Text(this.subName)
              .width("70%")
              .fontSize(11)
              .fontColor($r('app.color.text_tip'))
              .margin({ left: 10, top: 3 })
          }
        }
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
      })
      .padding({ left: 30, top: 40 })

      // 实时网速
      Row() {
        SymbolGlyph($r('sys.symbol.network_acceleration'))
          .fontSize(10)
          .fontColor([$r('app.color.text_light')])
        Text(this.currentNetDxSpeed)
          .fontSize("10vp")
          .fontColor($r("app.color.text_light"))
          .margin({ left: 3 })
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding({ right: 30, top: 40 })
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
      })
    }.width("100%").height("100%")
    .onClick(() => {
      this.showAndRefreshControlPanel()
    })
  }

  // 信息显示层
  @Builder
  InfoShowView() {
    RelativeContainer() {
      // 屏幕中间的提示
      if (this.centerTextShow) {
        Column() {
          Text(this.centerText)
            .fontSize(36)
            .fontColor($r('app.color.text_light'))
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 20,
          right: 20,
          top: 10,
          bottom: 10
        })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor($r('app.color.background_dark'))
        .opacity(0.6)
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
        })
        .margin({ top: 180 })
      }
      if (this.mCurrentOneSubTitle) {
        Column() {
          Text(this.mCurrentOneSubTitle.text)
            .fontSize(18)
            .fontColor($r('app.color.text_light'))
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 10,
          right: 10,
          top: 5,
          bottom: 5
        })
        .margin({ bottom: 100 })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor($r('app.color.background_dark'))
        .opacity(0.6)
        .alignRules({
          bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
          left: { anchor: "__container__", align: HorizontalAlign.Start },
          right: { anchor: "__container__", align: HorizontalAlign.End },
        })
      }
    }
    .width("100%").height("100%")
  }

  // 构建字幕选择菜单
  @Builder
  SubTitleMenuBuilder() {
    Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
      ForEach(this.mSubTitleList, (ele: MediaStream, index) => {
        Column() {
          Row() {
            Text(ele.DisplayTitle)
              .fontSize(12)
              .fontWeight(ele.Index === this.mCurrentSubTitleIndex ? FontWeight.Bold : undefined)
              .fontColor(ele.Index === this.mCurrentSubTitleIndex ? $r('app.color.main') : $r('app.color.text_main'))
          }
          .width('100%')
          .height(30)
          .justifyContent(FlexAlign.Center)
          .align(Alignment.Center)
          .onClick(() => {
            this.mCurrentSubTitleIndex = ele.Index
          })

          if (this.mSubTitleList && index != this.mSubTitleList.length - 1) {
            Divider().height(10).width('80%').color('#ccc')
          }
        }.padding(5).height(40)
      })
    }.width(300)
  }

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
            this.xComController.setXComponentSurfaceRect({ surfaceWidth: 0, surfaceHeight: 0 }); // 设置的长宽不是最终的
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
        this.InfoShowView()
        // 盖板，点一下显示控制层
        Stack()
          .width("100%")
          .height("100%")
          .onClick(() => {
            Logger.info("click player 22");
            this.showAndRefreshControlPanel()
          })
        // 控制条层
        // 控制条 网速 返回按钮
        if (this.showControlPanel) {
          this.controlPanelView()
        }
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
  // 播放器相关
  private avPlayer: media.AVPlayer | undefined = undefined
  xComController: XComponentController = new XComponentController()
  private surfaceID: string = ''
  @State @Watch('watchPlayStatusChange') mPlayerStatus: PlayerStatus = PlayerStatus.IDLE
  private mSeekRecordTime: number = -1 // seek之前记录的当前的播放进度
  private mAutoSubTitle: number = 0 // 自动开启中文字幕
  // 播放内容相关
  @State mediaUrl: string | undefined = undefined
  @State videoType: string = 'Series'
  @State itemId: string | undefined = undefined
  @State itemName: string | undefined = undefined
  @State subName: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodeList: EpisodesItem[] | undefined = undefined // 待播放剧集列表
  @State mCurrentEpisodeInfo: Item | EpisodesItem | undefined = undefined // 当前集的信息
  @State @Watch('watchSubTitleListChange') mSubTitleList: MediaStream[] | undefined = undefined // 字幕列表，原始信息
  @State mSubTitleMenuList: MenuElement[] | undefined = undefined // 字幕列表
  @State mSubTitleContent: string | undefined = undefined // 当前字幕内容
  @State mSubTitleContentList: SubTitleData[] | undefined = undefined // 字幕列表
  @State @Watch('watchCurrentSubTitleChange') mCurrentSubTitleIndex: number = -1 // 当前字幕索引,默认-1不使用字幕。
  private mWatchSubTitleTimer: number = 0
  @State @Watch('watchCurrentIndexChange') mCurrentIndex: number = 0
  @State playbackInfo: PlaybackResponse | undefined = undefined // 播放信息
  // 页面相关
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示
  @State mCurrentOneSubTitle: SubTitleData | undefined = undefined // 当前显示的单条字幕内容, 有内容就显示字幕
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时
  controlPanelShowEventId: number | undefined = undefined
  @State currentNetDxSpeed: string = '0KB/s'; // 网速
  @State aspRatio: number = 0.5;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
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
    this.init()
  }

  onWillDisappear() {
    this.stopReportProgress()
    this.doReportStop()
    this.hideLoadingWithSpeed()
    this.unregisterAVPlayerCallback(this.avPlayer as media.AVPlayer)
    this.avPlayer?.release()
    this.avPlayer = undefined
  }

  onShown() {
    this.setOrientation(this.screenMode);
    this.isWatchSpeed = true
    this.startWatchSpeed()
    this.startWatchSubTitle()
  }

  onHidden() {
    this.isWatchSpeed = false
    this.stopWatchSubTitle()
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
    if (this.isWatchSpeed) {
      setTimeout(() => {
        this.startWatchSpeed()
      }, 1000)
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

  // 开始监听字幕变化
  startWatchSubTitle() {
    // 创建一个10ms计时器，用来监控字幕变化
    this.mWatchSubTitleTimer = setInterval(() => {
      if ((this.mPlayerStatus === PlayerStatus.PLAYING || this.mPlayerStatus === PlayerStatus.PAUSED) &&
      this.mSubTitleContentList && this.mSubTitleContentList?.length > 0) {
        const _item = this.mSubTitleContentList.find((ele, i) => {
          return (ele?.startTime || 9999999999) <= this.currentTime && (ele.endTime || -1) >= this.currentTime
        })
        if (!_item || (this.mCurrentOneSubTitle as SubTitleData)?.id === _item?.id) {
          return
        }
        this.mCurrentOneSubTitle = _item
        Logger.info("mCurrentOneSubTitle 展示字幕", JSON.stringify(this.mCurrentOneSubTitle))
        if (this.mCurrentOneSubTitle && this.mCurrentOneSubTitle.startTime && this.mCurrentOneSubTitle.endTime) {
          const duration = this.mCurrentOneSubTitle?.endTime - this.mCurrentOneSubTitle?.startTime
          const _speed = this.speed.replace('f', '')
          setTimeout(() => {
            this.mCurrentOneSubTitle = undefined
            Logger.info("mCurrentOneSubTitle 隐藏字幕", JSON.stringify(this.mCurrentOneSubTitle))
          }, duration / Number(_speed))
        }
      }
    }, 5)
  }

  stopWatchSubTitle() {
    clearInterval(this.mWatchSubTitleTimer)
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
      Logger.info("loadSubTitle", subTitleUrl)
      const response: ResponseResult = await MediaRequest.getSubTitleContent(subTitleUrl)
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
    if (this.mCurrentEpisodeInfo) {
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

  // 开始播放
  async play(reset = false) {
    if (reset) {
      // 重置资源，AVPlayer重新进入idle状态，允许更换资源url。
      if (this.mPlayerStatus !== PlayerStatus.IDLE) {
        await this.avPlayer?.reset()
      }
      let mediaSource: media.MediaSource = media.createMediaSourceWithUrl(this.mediaUrl);
      let playbackStrategy: media.PlaybackStrategy = {
        preferredWidth: 1,
        preferredHeight: 2,
        preferredBufferDuration: 3,
        preferredHdr: false
      };
      // 设置媒体来源和播放策略
      await this.avPlayer?.setMediaSource(mediaSource, playbackStrategy);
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
    this.centerText = ">> 30"
    this.centerTextShow = true
    this.loadingController.open()
    this.mSeekRecordTime = this.currentTime + seekTime
    this.avPlayer?.seek(this.currentTime + seekTime, media.SeekMode.SEEK_NEXT_SYNC)
  }

  // 快退
  backForward(seekTime: number = 15 * 1000) {
    this.centerText = "<< 15"
    this.centerTextShow = true
    this.loadingController.open()
    this.mSeekRecordTime = this.currentTime + seekTime
    this.avPlayer?.seek(this.currentTime - seekTime, media.SeekMode.SEEK_PREV_SYNC)
  }

  // 监控播放器状态变化
  watchPlayStatusChange() {
    switch (this.mPlayerStatus) {
      case PlayerStatus.INITIALIZED:
        this.avPlayer?.prepare(); // 初始化完成，进入准备状态
        break;
      case PlayerStatus.PREPARED:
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
          }
          if (_playedPercentage > 0) {
            this.currentTime = this.totalTime * _playedPercentage / 100
            this.avPlayer?.seek(this.currentTime);
          }
          this.loadSubTitle()
          this.avPlayer?.play(); // 准备完成
          this.doReportPlay(StringUtil.ms2Ticks(this.currentTime))
          // 开始循环上报播放进度
          this.startReportProgress()
        }
        this.mSeekRecordTime = -1
        break;
      case PlayerStatus.COMPLETED:
        this.nextEpisode()
        break;
      default:

        break;
    }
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

  // 取消注册avplayer回调函数
  unregisterAVPlayerCallback(avPlayer: media.AVPlayer) {
    avPlayer.off('startRenderFrame');
    avPlayer.off('seekDone');
    avPlayer.off('error');
    avPlayer.off('stateChange');
    avPlayer.off('timeUpdate');
    avPlayer.off('videoSizeChange');
    avPlayer.off('durationUpdate');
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

  // 开始播放时，报告给服务器
  async doReportPlay(playbackPositionTicks: number) {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportPlaybackStart({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: playbackPositionTicks || 0,
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放失败")
        return
      }
    }
  }

  // 播放中，更新播放进度
  async doReportProgress() {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportProgress({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: StringUtil.ms2Ticks(this.currentTime),
        IsPaused: this.mPlayerStatus === PlayerStatus.PAUSED,
        VolumeLevel: 100,
        CanSeek: true
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放进度失败")
        return
      }
    }
  }

  // 报告播放结束
  async doReportStop() {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportPlaybackStopped({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: StringUtil.ms2Ticks(this.currentTime),
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放结束失败")
        return
      }
    }
  }

  // 开始定时轮训上报播放进度
  startReportProgress() {
    let that = this;
    clearInterval(this.reportProgressListener)
    this.reportProgressListener = setInterval(() => {
      if (that.mPlayerStatus === PlayerStatus.PLAYING) {
        that.doReportProgress();
      }
    }, 8 * 1000);
  }

  // 停止定时轮训上报播放进度
  stopReportProgress() {
    clearInterval(this.reportProgressListener)
  }
}

export default Player

@Extend(Image)
function controlLeftImageStyle() {
  .height("12vp")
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
