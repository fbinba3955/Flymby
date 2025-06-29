/**
 * 控制栏组件
 * @description:
 * @author shijianting
 * @date 2025/06/19
 */
import { DateUtil } from "../utils/DateUtil";
import { AVCastPicker, AVCastPickerState } from "@kit.AVSessionKit";
import { BrightnessUtil } from "../utils/BrightnessUtil";
import { VolumeUtil } from "../utils/VolumeUtil";
import settings from "@ohos.settings";
import { WlTrackInfoBean } from "libwlmedia/src/main/ets/com/ywl5320/wlmedia/bean/WlTrackInfoBean";
import { Logger } from "../utils/Logger";
import { SubTitleInfo } from "../model/SubTitleInfo";
import { StringUtil } from "../utils/StringUtil";
import { VideoPlayerParam } from "./VideoPlayerView";
import { NetSpeedManager } from "../utils/NetSpeedManager";
import { LogUtil } from "@pura/harmony-utils";
import { SubTitleData } from "../model/SubTitleData";
import { SubTitleView, SubTitleViewController } from "./SubTitleView";

/**
 * 通用状态指示器组件
 */
@Component
struct StatusIndicator {
  @Prop visible: boolean = false
  @Prop mainText: string = ""
  @Prop subText?: string
  @Prop mainTextColor?: Resource = $r('app.color.white')
  @Prop subTextColor?: Resource = $r('app.color.main')

  build() {
    if (this.visible) {
      Row() {
        Text(this.mainText)
          .fontSize(24)
          .fontColor(this.mainTextColor)
          .fontWeight(FontWeight.Bold)
          .margin({ right: this.subText ? 8 : 0 })

        if (this.subText) {
          Text(this.subText)
            .fontSize(20)
            .fontColor(this.subTextColor)
            .fontWeight(FontWeight.Bold)
        }
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor($r('app.color.black'))
      .borderRadius(8)
      .opacity(0.8)
      .position({ x: "50%", y: "20%" })
      .translate({ x: '-50%', y: 0 })
      .animation({
        duration: 200,
        curve: Curve.EaseInOut
      })
    }
  }
}

@Component
export struct ControlPanelView {

  @LocalStorageLink('subTitleDisplayList') mPlayerSubTitleList: SubTitleInfo[] = [] // 播放器使用的字幕列表，给系统播放器选择字幕使用
  @LocalStorageLink('subTitleIndex') mCurrentSubTitleIndex: number = -1 // 当前选中的字幕索引，给系统播放器使用
  @LocalStorageLink('subTitleContentList') mSubTitleContentList: SubTitleData[] | undefined = undefined // 单个字幕的内容列表，传递给系统播放器展示使用
  @LocalStorageLink('subTitleLoading') loadingSubTitle: boolean = false

  @Prop canLast: boolean = false
  @Prop canNext: boolean = false
  @Prop subtitleTracks: SubTitleInfo[]
  @Prop videoTracks: WlTrackInfoBean[]
  @Prop audioTracks: WlTrackInfoBean[]
  @Prop currentSubTitleIndex: number
  @Prop currentAudioTrackIndex: number
  @Prop innerPlayerSubTitleList: SubTitleInfo[] = []
  @Prop speed: string
  @Prop @Watch("updateSystemTime") currentTime: number
  @Prop totalTime: number
  @Prop playing: boolean
  @Prop itemName: string
  @Prop subName: string
  @Prop videoPlayerParam: VideoPlayerParam
  @Prop windowHeight: number = 0 // vp
  @Prop windowWidth: number = 0 // vp
  @Prop @Watch('indicatorVisibleChange') indicatorVisible: boolean = false
  @Prop indicatorMainText: string = ""
  @Prop indicatorSubText: string = ""

  private mSubTitleViewController: SubTitleViewController = new SubTitleViewController()
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示

  // 实时网速
  private mNetSpeedManager: NetSpeedManager = new NetSpeedManager()
  @State currentNetDxSpeed: string = '0KB/s'

  @State showControlPanel: boolean = false
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时

  // 手势相关
  gestureStartX: number = 0
  controlPanelShowEventId: number | undefined = undefined

  // 滑动进度相关
  @State isSliding: boolean = false // 是否正在滑动
  @State slidingTime: number = 0 // 滑动时的临时时间
  originalTime: number = 0 // 滑动开始时的原始时间

  // 亮度调节相关
  @State isAdjustingBrightness: boolean = false // 是否正在调节亮度
  @State currentBrightness: number = 0.5 // 当前亮度值 (0-1)
  @State slidingBrightness: number = 0.5 // 滑动时的临时亮度值
  brightnessGestureStartY: number = 0 // 亮度手势开始Y坐标
  originalBrightness: number = 0.5 // 滑动开始时的原始亮度
  lastBrightnessUpdateTime: number = 0 // 上次亮度更新时间
  brightnessUpdateThrottle: number = 50 // 亮度更新节流时间间隔(ms)

  // 音量调节相关
  @State isAdjustingVolume: boolean = false // 是否正在调节音量
  @State currentVolume: number = 0.5 // 当前音量值 (0-1)
  @State slidingVolume: number = 0.5 // 滑动时的临时音量值
  volumeGestureStartY: number = 0 // 音量手势开始Y坐标
  originalVolume: number = 0.5 // 滑动开始时的原始音量
  lastVolumeUpdateTime: number = 0 // 上次音量更新时间
  volumeUpdateThrottle: number = 50 // 音量更新节流时间间隔(ms)

  // 长按倍速播放相关
  @State isLongPressing: boolean = false // 是否正在长按倍速播放
  @State originalSpeed: string = "1f" // 长按前的原始播放速度
  longPressTimer: number | undefined = undefined // 长按定时器

  // 操作锁定相关
  @State isOperationLocked: boolean = false // 是否锁定操作

  // 指示器相关
  @State mIndicatorVisible: boolean = false
  @State mIndicatorMainText: string = ""
  @State mIndicatorSubText: string = ""

  @Builder
  customBuilder() {
  };

  async aboutToAppear(): Promise<void> {
    this.updateSystemTime()
    this.initSys()
    // 初始化BrightnessUtil
    await BrightnessUtil.initWindow(getContext(this))
    // 使用默认亮度而不是缓存的亮度
    const defaultBrightness = BrightnessUtil.getCurrentWindowBright()
    Logger.info(`BrightnessUtil 当前屏幕亮度: ${defaultBrightness}`)
    if (defaultBrightness < 0) {
      this.currentBrightness = Number(settings.getValueSync(getContext(this), settings.display.SCREEN_BRIGHTNESS_STATUS, "10")) / 255
      this.slidingBrightness = this.currentBrightness
    } else {
      this.currentBrightness = defaultBrightness
      this.slidingBrightness = defaultBrightness
    }

    // 应用默认亮度到视频页面
    BrightnessUtil.updateVideoBrightness(defaultBrightness)

    // 初始化VolumeUtil
    await VolumeUtil.initVolumeManager()
    // 获取当前系统音量
    this.currentVolume = await VolumeUtil.getMediaVolume()
    this.slidingVolume = this.currentVolume
    Logger.info(`初始化音量: ${this.currentVolume}`)
    this.mSubTitleViewController.startWatch()
  }

  async aboutToDisappear(): Promise<void> {
    // 退出视频页面时恢复默认亮度
    await BrightnessUtil.exitVideoPage()
    // 清理定时器
    if (this.controlPanelShowEventId) {
      clearInterval(this.controlPanelShowEventId)
      this.controlPanelShowEventId = undefined
    }
    // 清理长按倍速播放状态
    if (this.isLongPressing) {
      this.endLongPressSpeedUp()
    }

    this.mNetSpeedManager.isWatchSpeed = false
    this.mSubTitleViewController.stopWatch()

    // 把变量清空
    this.mPlayerSubTitleList = []
    this.mCurrentSubTitleIndex = -1
    this.mSubTitleContentList = undefined
    this.loadingSubTitle = false
  }

  getSubList() {
    if (this.videoPlayerParam.playerType === 'wl') {
      return this.subtitleTracks || [];
    } else {
      return this.mPlayerSubTitleList || [];
    }
  }

  getSubIndex() {
    if (this.videoPlayerParam.playerType === 'wl') {
      return this.currentSubTitleIndex;
    } else {
      return this.mCurrentSubTitleIndex;
    }
  }

  indicatorVisibleChange() {
    this.mIndicatorVisible = this.indicatorVisible
  }

  initSys() {
    // 初始化网络监控
    this.mNetSpeedManager.isWatchSpeed = true
    this.mNetSpeedManager.startWatchSpeed()
    this.mNetSpeedManager.onNetSpeedChange = (value: string) => {
      this.currentNetDxSpeed = value
    }
  }

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  fastForward: (value: number) => void = () => {
  };
  backForward: (value: number) => void = () => {
  };
  nextEpisode: () => void = () => {
  };
  lastEpisode: () => void = () => {
  };
  changeScreenMode: () => void = () => {
  };
  onSlideOver: (value: number) => void = () => {
  };
  onSliding: (value: number) => void = () => {
  };
  pause: () => void = () => {
  };
  play: () => void = () => {
  };
  onSpeedChange: (speed: string) => void = () => {
  };
  onCurrentSubTitleChange: (index: number, ele: SubTitleInfo) => void = () => {
  };
  onCurrentAudioTrackChange: (index: number, ele: WlTrackInfoBean) => void = () => {
  };
  setVolume: (volume: number) => void = (volume: number) => {
    VolumeUtil.setMediaVolume(volume);
  };
  getVolume: () => number = () => {
    // 注意：这是同步方法，实际音量获取是异步的
    // 在实际使用中建议使用异步方法获取音量
    return this.currentVolume;
  };

  // 是横屏吗
  isLandscape(): boolean {
    return this.windowWidth > this.windowHeight;
  }

  // 开始长按倍速播放
  startLongPressSpeedUp() {
    if (this.isLongPressing) return

    this.isLongPressing = true
    this.mIndicatorMainText = "2x"
    this.mIndicatorSubText = ">>"
    this.originalSpeed = this.speed
    this.showControlPanel = false // 隐藏控制面板

    // 设置为2倍速
    this.onSpeedChange('2f')
    Logger.info('开始长按倍速播放，原始速度：' + this.originalSpeed)
  }

  // 结束长按倍速播放
  endLongPressSpeedUp() {
    if (!this.isLongPressing) return

    this.mIndicatorMainText = ""
    this.mIndicatorSubText = ""
    this.isLongPressing = false

    // 恢复原始播放速度
    this.onSpeedChange(this.originalSpeed)
    Logger.info('结束长按倍速播放，恢复速度：' + this.originalSpeed)

    // 清理定时器
    if (this.longPressTimer) {
      clearTimeout(this.longPressTimer)
      this.longPressTimer = undefined
    }
  }

  // 切换操作锁定状态
  toggleOperationLock() {
    this.isOperationLocked = !this.isOperationLocked
    Logger.info(`操作锁定状态切换: ${this.isOperationLocked}`)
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

  // 构建字幕选择菜单
  @Builder
  SubTitleMenuBuilder() {
    Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
      ForEach(this.getSubList(), (ele: SubTitleInfo, index) => {
        Column() {
          Column() {
            Text(ele.title)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(index === this.getSubIndex() ? $r('app.color.main') : $r('app.color.text_main'))
            if (ele.subTitle) {
              Text(ele.subTitle)
                .fontSize(10)
                .fontColor(index === this.getSubIndex() ? $r('app.color.main') : $r('app.color.text_tip'))
                .margin({ top: 3 })
            }
          }
          .width('100%')
          .height(30)
          .justifyContent(FlexAlign.Center)
          .align(Alignment.Center)
          .onClick(() => {
            if (this.videoPlayerParam.playerType === 'wl') {
              this.onCurrentSubTitleChange(index, ele)
            } else {
              this.mCurrentSubTitleIndex = index
            }
          })

          if (this.subtitleTracks && index != this.subtitleTracks.length - 1) {
            Divider().height(10).width('80%').color($r('sys.color.ohos_id_color_button_divider'))
          }
        }.padding(5).height(40)
      })
    }.width(300)
  }

  // 构建音轨选择菜单
  @Builder
  AudioTrackMenuBuilder() {
    Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
      ForEach(this.audioTracks, (ele: WlTrackInfoBean, index) => {
        Column() {
          Column() {
            Text(ele.language || `音轨 ${index + 1}`)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(index === this.currentAudioTrackIndex ? $r('app.color.main') : $r('app.color.text_main'))
            Text(ele.codecName?.toString() || '未知格式')
              .fontSize(10)
              .fontColor(index === this.currentAudioTrackIndex ? $r('app.color.main') : $r('app.color.text_tip'))
              .margin({ top: 3 })
          }
          .width('100%')
          .height(30)
          .justifyContent(FlexAlign.Center)
          .align(Alignment.Center)
          .onClick(() => {
            this.onCurrentAudioTrackChange(index, ele)
          })

          if (this.audioTracks && index != this.audioTracks.length - 1) {
            Divider().height(10).width('80%').color($r('sys.color.ohos_id_color_button_divider'))
          }
        }.padding(5).height(40)
      })
    }.width(300)
  }

  build() {
    RelativeContainer() {
      // 盖板 - 响应触摸事件
      Stack() {}
      .width("100%")
      .height("100%")
      .gesture(
        // 长按手势实现倍速播放 - 应用到整个盖板
        LongPressGesture({ repeat: false, duration: 500 })
          .onAction((event: GestureEvent) => {
            // 锁定状态下不响应长按手势
            if (this.isOperationLocked) return

            this.startLongPressSpeedUp()
          })
          .onActionEnd(() => {
            // 锁定状态下不响应长按手势
            if (this.isOperationLocked) return

            this.endLongPressSpeedUp()
          })
          .onActionCancel(() => {
            // 锁定状态下不响应长按手势
            if (this.isOperationLocked) return

            this.endLongPressSpeedUp()
          })
      )
      .gesture(
        // 横向滑动进度调节 - 应用到整个盖板
        PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 20 })
          .onActionStart((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用进度调节
            if (this.isLongPressing) return

            // 记录手势开始位置和时间（转换为px单位）
            this.gestureStartX = event.fingerList[0].globalX
            const gestureStartY = event.fingerList[0].globalY
            this.originalTime = this.currentTime
            this.slidingTime = this.currentTime
            this.isSliding = true

            // 滑动期间显示底部控制面板
            this.showControlPanel = true
            // 清除可能存在的自动隐藏定时器
            if (this.controlPanelShowEventId) {
              clearInterval(this.controlPanelShowEventId)
              this.controlPanelShowEventId = undefined
            }
          })
          .onActionUpdate((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用进度调节
            if (this.isLongPressing) return

            // 实时计算滑动距离并更新临时进度（转换为px单位）
            const currentX = event.fingerList[0].globalX
            const deltaX = currentX - this.gestureStartX

            // 根据滑动距离计算时间偏移量，使用实际窗口宽度调整灵敏度
            const screenWidth = this.windowWidth > 0 ? this.windowWidth : 400 // 使用实际窗口宽度

            // 防止totalTime为0导致的除零错误
            if (this.totalTime <= 0) {
              return
            }

            const sensitivity = this.totalTime / screenWidth // 动态调整灵敏度
            const timeOffset = deltaX * sensitivity * 0.3 // 降低灵敏度倍数
            let newTime = this.originalTime + timeOffset

            // 限制在有效范围内，但留出一些缓冲空间避免边界问题
            newTime = Math.max(0.1, Math.min(newTime, this.totalTime - 0.1))
            this.slidingTime = newTime

            Logger.info(`滑动更新: deltaX=${deltaX}, screenWidth=${screenWidth}, sensitivity=${sensitivity}, timeOffset=${timeOffset}, newTime=${newTime}`)
          })
          .onActionEnd((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用进度调节
            if (this.isLongPressing) return

            // 计算最终滑动距离（转换为px单位）
            const endX = event.fingerList[0].globalX
            const deltaX = endX - this.gestureStartX

            this.isSliding = false
            // 滑动结束后隐藏控制面板
            this.showControlPanel = false

            Logger.info(`滑动结束: deltaX=${deltaX}, slidingTime=${this.slidingTime}`)

            // 只要有滑动就执行进度重新定位，不限制最小距离
            if (deltaX !== 0) {
              // 确保slidingTime在有效范围内
              const finalTime = Math.max(0, Math.min(this.slidingTime, this.totalTime))
              Logger.info(`执行时间跳转: ${finalTime}`)
              // 执行实际的时间跳转
              this.onSlideOver(finalTime)
            } else {
              // 没有滑动，保持原始时间
              Logger.info(`没有滑动，保持原始时间: ${this.originalTime}`)
              this.slidingTime = this.originalTime
            }
          })
          .onActionCancel(() => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用进度调节
            if (this.isLongPressing) return

            // 手势被取消，恢复原始状态
            this.isSliding = false
            this.slidingTime = this.originalTime
            // 隐藏控制面板
            this.showControlPanel = false
          })
      )
      .gesture(
        // 双击手势 - 基于坐标位置区分快退/快进
        TapGesture({ count: 2, fingers: 1 })
          .onAction((event: GestureEvent) => {
            // 锁定状态下不响应双击手势
            if (this.isOperationLocked) return
            // 长按期间禁用双击手势
            if (this.isLongPressing) return

            // 获取点击坐标（原始坐标，可能是vp单位）
            const originalTapX = event.fingerList[0].globalX
            // 转换为px单位以与窗口尺寸保持一致
            const tapX = originalTapX
            const screenWidth = this.windowWidth > 0 ? this.windowWidth : 400

            // 根据点击坐标判断左右侧：左侧30%为快退，右侧30%为快进
            if (tapX < screenWidth * 0.3) {
              // 左侧30%区域 - 快退
              this.backForward(-1)
              Logger.info(`双击快退: tapX=${tapX}, screenWidth=${screenWidth}`)
            } else if (tapX > screenWidth * 0.7) {
              // 右侧30%区域 - 快进
              this.fastForward(-1)
              Logger.info(`双击快进: tapX=${tapX}, screenWidth=${screenWidth}`)
            } else {
              Logger.info(`中间区域，不响应双击手势: tapX=${tapX}, 区域范围=[${screenWidth * 0.3}, ${screenWidth * 0.7}]`)
            }
            // 中间40%区域不响应双击手势
          })
      )
      .gesture(
        // 单击手势 - 显示/隐藏控制面板
        TapGesture({ count: 1, fingers: 1 })
          .onAction(() => {
            // 锁定状态下也响应点击显示控制面板（但只显示锁定图标和右上角信息）
            this.showAndRefreshControlPanel()
          })
      )
      .gesture(
        // 垂直滑动手势 - 基于坐标位置区分亮度/音量调节
        PanGesture({ fingers: 1, direction: PanDirection.Vertical, distance: 20 })
          .onActionStart((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用垂直滑动手势
            if (this.isLongPressing) return

            // 获取手势开始坐标（原始坐标，可能是vp单位）
            const originalStartX = event.fingerList[0].globalX
            const originalStartY = event.fingerList[0].globalY

            // 转换为px单位以与窗口尺寸保持一致
            const startX = originalStartX
            const startY = originalStartY
            const screenWidth = this.windowWidth > 0 ? this.windowWidth : 400

            // 根据X坐标判断是亮度调节还是音量调节：左侧30%为亮度，右侧30%为音量
            if (startX < screenWidth * 0.3) {
              // 左侧30%区域 - 亮度调节
              this.brightnessGestureStartY = startY
              this.originalBrightness = this.currentBrightness
              this.slidingBrightness = this.currentBrightness
              this.isAdjustingBrightness = true
              this.showControlPanel = false
              Logger.info(`开始亮度调节: startX=${startX}, screenWidth=${screenWidth}`)
            } else if (startX > screenWidth * 0.7) {
              // 右侧30%区域 - 音量调节
              this.volumeGestureStartY = startY
              this.originalVolume = this.currentVolume
              this.slidingVolume = this.currentVolume
              this.isAdjustingVolume = true
              this.showControlPanel = false
              Logger.info(`开始音量调节: startX=${startX}, screenWidth=${screenWidth}`)
            } else {
              Logger.info(`中间区域，不响应垂直手势: startX=${startX}, 区域范围=[${screenWidth * 0.3}, ${screenWidth * 0.7}]`)
            }
            // 中间40%区域不响应垂直滑动手势
          })
          .onActionUpdate((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用垂直滑动手势
            if (this.isLongPressing) return

            const currentY = event.fingerList[0].globalY

            if (this.isAdjustingBrightness) {
              // 亮度调节逻辑
              const deltaY = currentY - this.brightnessGestureStartY

              // 使用实际窗口高度计算亮度变化
              const screenHeight = this.windowHeight > 0 ? this.windowHeight : 800
              const sensitivity = 1.0 / screenHeight // 亮度调节灵敏度
              const brightnessOffset = -deltaY * sensitivity * 4 // 负号表示上滑增加亮度
              let newBrightness = this.originalBrightness + brightnessOffset

              // 限制在有效范围内
              newBrightness = Math.max(0.01, Math.min(newBrightness, 1.0))
              this.slidingBrightness = newBrightness

              // 滑动期间实时设置亮度，使用节流避免频繁调用
              const currentTime = Date.now()
              if (currentTime - this.lastBrightnessUpdateTime > this.brightnessUpdateThrottle) {
                BrightnessUtil.setBrightness(newBrightness, BrightnessUtil.getConstants().SET_BRIGHTNESS_SLIDE)
                this.lastBrightnessUpdateTime = currentTime
                Logger.info(`实时设置亮度: ${newBrightness}`)
              }

              Logger.info(`亮度调节: deltaY=${deltaY}, brightnessOffset=${brightnessOffset}, newBrightness=${newBrightness}`)
            } else if (this.isAdjustingVolume) {
              // 音量调节逻辑
              const deltaY = currentY - this.volumeGestureStartY

              // 使用实际窗口高度计算音量变化
              const screenHeight = this.windowHeight > 0 ? this.windowHeight : 800
              const sensitivity = 1.0 / screenHeight // 音量调节灵敏度
              const volumeOffset = -deltaY * sensitivity * 4 // 负号表示上滑增加音量
              let newVolume = this.originalVolume + volumeOffset

              // 限制在有效范围内
              newVolume = Math.max(0.0, Math.min(newVolume, 1.0))
              this.slidingVolume = newVolume

              // 滑动期间实时设置音量，使用节流避免频繁调用
              const currentTime = Date.now()
              if (currentTime - this.lastVolumeUpdateTime > this.volumeUpdateThrottle) {
                VolumeUtil.setMediaVolume(newVolume)
                this.lastVolumeUpdateTime = currentTime
                Logger.info(`实时设置音量: ${newVolume}`)
              }

              Logger.info(`音量调节: deltaY=${deltaY}, volumeOffset=${volumeOffset}, newVolume=${newVolume}`)
            }
          })
          .onActionEnd((event: GestureEvent) => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用垂直滑动手势
            if (this.isLongPressing) return

            const endY = event.fingerList[0].globalY

            if (this.isAdjustingBrightness) {
              // 亮度调节结束
              const deltaY = endY - this.brightnessGestureStartY
              this.isAdjustingBrightness = false

              if (deltaY !== 0) {
                // 确保设置最终亮度值并更新缓存
                this.currentBrightness = this.slidingBrightness
                BrightnessUtil.setBrightness(this.currentBrightness, BrightnessUtil.getConstants().SET_BRIGHTNESS_SLIDE)
                BrightnessUtil.setPageBrightness('video', this.currentBrightness)
                Logger.info(`亮度调节结束，设置最终亮度: ${this.currentBrightness}`)
              } else {
                // 没有滑动，保持原始亮度
                this.slidingBrightness = this.originalBrightness
              }
            } else if (this.isAdjustingVolume) {
              // 音量调节结束
              const deltaY = endY - this.volumeGestureStartY
              this.isAdjustingVolume = false

              if (deltaY !== 0) {
                // 确保设置最终音量值
                this.currentVolume = this.slidingVolume
                VolumeUtil.setMediaVolume(this.currentVolume)
                Logger.info(`音量调节结束，设置最终音量: ${this.currentVolume}`)
              } else {
                // 没有滑动，保持原始音量
                this.slidingVolume = this.originalVolume
              }
            }
          })
          .onActionCancel(() => {
            // 锁定状态下不响应手势
            if (this.isOperationLocked) return
            // 长按期间禁用垂直滑动手势
            if (this.isLongPressing) return

            if (this.isAdjustingBrightness) {
              // 亮度调节被取消，恢复原始状态
              this.isAdjustingBrightness = false
              this.slidingBrightness = this.originalBrightness
            } else if (this.isAdjustingVolume) {
              // 音量调节被取消，恢复原始状态
              this.isAdjustingVolume = false
              this.slidingVolume = this.originalVolume
            }
          })
      )

      // 左上角返回按钮和标题
      if (this.showControlPanel && !this.isLongPressing && !this.isOperationLocked) {
        Row() {
          SymbolGlyph($r('sys.symbol.arrow_left'))
            .fontSize(20)
            .fontColor([$r('app.color.white')])
            .width(20)
            .height(20)
          Column() {
            Text(this.itemName)
              .constraintSize({maxWidth: "70%"})
              .fontSize(13)
              .fontColor($r('app.color.white'))
              .margin({ left: 10 })
            if (this.subName) {
              Text(this.subName)
                .constraintSize({maxWidth: "70%"})
                .fontSize(11)
                .fontColor($r('app.color.white_gray'))
                .margin({ left: 10, top: 3 })
            }
          }
          .alignItems(HorizontalAlign.Start)
        }
        .position({ x: 20, y: 30 })
        .padding({ left: 10, top: 10, right: 10, bottom: 10 })
        .backgroundColor($r('app.color.black'))
        .borderRadius("10vp")
        .opacity(0.6)
        .clickEffect({
          scale: 0.9,
          level: ClickEffectLevel.LIGHT
        })
        .onClick(() => {
          this.navPathStack?.pop()
        })
      }

      // 操作锁定按钮 - 控制面板显示时显示
      if (this.showControlPanel && !this.isLongPressing) {
        SymbolGlyph(this.isOperationLocked ? $r('sys.symbol.lock') : $r('sys.symbol.lock_open'))
          .fontSize(30)
          .fontColor([$r('app.color.white')])
          .opacity(0.8)
          .clickEffect({
            scale: 0.8,
            level: ClickEffectLevel.LIGHT
          })
          .padding(5)
          .opacity(0.6)
          .borderRadius("10vp")
          .backgroundColor($r('app.color.black'))
          .position({ x: '5%', y: '50%' })
          .translate({ x: 0, y: '-50%' })
          .onClick(() => {
            this.toggleOperationLock()
          })
      }

      // 右上角信息显示 - 锁定状态下也遵循控制面板显示规则
      if (this.showControlPanel && !this.isLongPressing) {
        Row() {
          // 实时网速
          Row() {
            SymbolGlyph($r('sys.symbol.network_acceleration'))
              .fontSize(10)
              .fontColor([$r('app.color.white')])
            Text(this.currentNetDxSpeed)
              .fontSize("10vp")
              .fontColor($r('app.color.white'))
              .margin({ left: 3 })
          }
          .margin({right: 10})
          .justifyContent(FlexAlign.End)
          // 当前时间
          Row() {
            Text(this.systemTime)
              .fontSize("10vp")
              .fontColor($r("app.color.white"))
          }
          .justifyContent(FlexAlign.End)
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .padding(10)
        .position(this.isLandscape() ? { x: '95%', y: 30 } : {x: 20, y: 100})
        .translate(this.isLandscape() ? { x: '-100%', y: 0 } : {x: 0, y: 0})
        .margin({ right: 20 })
        .backgroundColor($r('app.color.black'))
        .borderRadius("10vp")
        .opacity(0.6)
      }

      // 中央播放控制按钮
      if (this.showControlPanel && !this.isLongPressing && !this.isOperationLocked) {
        Row() {
          SymbolGlyph(this.playing ? $r('sys.symbol.pause') : $r('sys.symbol.play'))
            .fontSize(40)
            .fontColor([$r('app.color.white')])
            .clickEffect({
              scale: 0.5,
              level: ClickEffectLevel.LIGHT
            })
            .onClick(() => {
              if (this.playing) {
                this.pause()
              } else {
                this.play()
              }
            })
        }
        .position({ x: '50%', y: '50%' })
        .translate({ x: '-50%', y: '-50%' })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .height(100)
        .width("70%")
      }

      // 底部控制条
      if (this.showControlPanel && !this.isLongPressing && !this.isOperationLocked) {
        Stack() {
          Column() {
            Row() {
              // 左侧：上一个下一个按钮
              Row() {
                if (this.canLast) {
                  SymbolGlyph($r('sys.symbol.backward_end_fill'))
                    .fontSize(20)
                    .fontColor([$r('app.color.white')])
                    .margin({ right: 30 })
                    .clickEffect({
                      scale: 0.8,
                      level: ClickEffectLevel.LIGHT
                    })
                    .onClick(() => {
                      this.lastEpisode()
                    })
                }
                if (this.canNext) {
                  SymbolGlyph($r('sys.symbol.forward_end_fill'))
                    .fontColor([$r('app.color.white')])
                    .fontSize(20)
                    .margin({ right: 0 })
                    .clickEffect({
                      scale: 0.8,
                      level: ClickEffectLevel.LIGHT
                    })
                    .onClick(() => {
                      this.nextEpisode()
                    })
                }
              }
              .alignItems(VerticalAlign.Center)
              .justifyContent(FlexAlign.Start)

              Blank()

              // 右侧：字幕音轨倍速转向按钮
              Row() {
                if (this.getSubList().length > 0) {
                  if (this.loadingSubTitle) {
                    LoadingProgress()
                      .width(20)
                      .height(20)
                      .margin({ right: 30 })
                      .color($r('app.color.white'))
                  } else {
                    SymbolGlyph($r('sys.symbol.textformat_size_square'))
                      .fontSize(20)
                      .margin({ right: 30 })
                      .fontColor([$r('app.color.white')])
                      .clickEffect({
                        scale: 0.8,
                        level: ClickEffectLevel.LIGHT
                      })
                      .bindMenu(this.SubTitleMenuBuilder())
                  }
                }
                if (this.audioTracks && this.audioTracks.length > 0) {
                  SymbolGlyph($r('sys.symbol.music'))
                    .fontSize(20)
                    .margin({ right: 30 })
                    .fontColor([$r('app.color.white')])
                    .clickEffect({
                      scale: 0.8,
                      level: ClickEffectLevel.LIGHT
                    })
                    .bindMenu(this.AudioTrackMenuBuilder())
                }
                Text(this.speed.replace("f", "x"))
                  .fontSize(18)
                  .margin({ right: 30 })
                  .clickEffect({
                    scale: 0.8,
                    level: ClickEffectLevel.LIGHT
                  })
                  .fontColor($r('app.color.white'))
                  .bindMenu([
                    {
                      value: '1x',
                      action: () => {
                        this.onSpeedChange('1f')
                      }
                    },
                    {
                      value: '1.25x',
                      action: () => {
                        this.onSpeedChange('1.25f')
                      }
                    },
                    {
                      value: '1.5x',
                      action: () => {
                        this.onSpeedChange('1.5f')
                      }
                    },
                    {
                      value: '2x',
                      action: () => {
                        this.onSpeedChange('2f')
                      }
                    }
                  ])
                SymbolGlyph($r('sys.symbol.rotate_left'))
                  .fontSize(20)
                  .fontColor([$r('app.color.white')])
                  .margin({ right: 0 })
                  .clickEffect({
                    scale: 0.8,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.changeScreenMode()
                  })
              }
              .alignItems(VerticalAlign.Center)
              .justifyContent(FlexAlign.End)
            }
            .width("100%")
            .padding({ left: "10vp", right: "10vp" })
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 0 })

            Row() {
              Text(StringUtil.number2time(this.isSliding ? this.slidingTime : this.currentTime))
                .fontSize("10vp")
                .fontColor(this.isSliding ? $r('app.color.main') : $r("app.color.white"))
              Slider({
                value: this.isSliding ? this.slidingTime : this.currentTime,
                min: 0,
                max: this.totalTime,
                style: SliderStyle.OutSet
              })
                .blockColor(this.isSliding ? $r('app.color.main') : $r('app.color.white'))// 滑块颜色
                .blockSize({ width: 10, height: 10 })// 滑块大小
                .trackColor($r('app.color.dark_gray'))// 未滑动部分颜色
                .selectedColor(this.isSliding ? $r('app.color.main') : $r('app.color.white'))// 已滑动部分颜色
                .stepColor($r('app.color.main'))
                .stepSize(1)
                .trackThickness(5)
                .showTips(false)
                .layoutWeight(1)
                .onChange((value: number, mode: SliderChangeMode) => {
                  if (mode === SliderChangeMode.End) { // 滑动结束与点击
                    this.onSlideOver(value)
                  } else if (mode === SliderChangeMode.Click) {
                    // 不知道为什么点击事件会再执行一次SliderChangeMode.End，所有这里的点击回调不触发，避免重复回调
                    // this.onSlideOver(value)
                  } else if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) { // 滑动开始与滑动中
                    this.onSliding(value)
                  }
                })
              Text(StringUtil.number2time(this.totalTime))
                .fontSize("10vp")
                .fontColor($r("app.color.white"))
            }
            .alignItems(VerticalAlign.Center)
            .justifyContent(FlexAlign.Center)
          }
          .padding({ left: "20vp", right: "20vp", top: 15 })
          .width("90%")
          .height('auto')
          .margin({bottom: 25})
        }
        .position({ x: 0, y: '100%' })
        .translate({ x: 0, y: '-100%' })
        .width("100%")
        .backgroundImage($r('app.media.bg_gradient_trans_down_up'), ImageRepeat.NoRepeat)
        .backgroundImageSize({ width: '100%', height: '100%' })
      }

      // 亮度调节指示器
      if (this.isAdjustingBrightness && !this.isLongPressing && !this.isOperationLocked) {
        Stack({ alignContent: Alignment.Start }) {
          // 使用Slider组件实现更流畅的亮度条
          Slider({
            value: this.isAdjustingBrightness ? this.slidingBrightness : this.currentBrightness,
            min: 0.01,
            max: 1,
            step: 0.01,
            style: SliderStyle.InSet,
            direction: Axis.Vertical,
            reverse: true
          })
          .trackColor('#66A0A0A4')
          .blockColor(Color.Transparent)
          .selectedColor(Color.White)
          .height(200)
          .width(8)
          .margin({ left: 24, bottom: 24 })
          .enabled(false) // 禁用交互，仅用于显示

          // 亮度图标和百分比
          Column() {
            SymbolGlyph($r('sys.symbol.sun_max'))
              .fontSize(20)
              .fontColor([$r('app.color.white')])
              .margin({ bottom: 10 })

            Text(`${Math.round((this.isAdjustingBrightness ? this.slidingBrightness : this.currentBrightness) * 100)}`)
              .fontSize(12)
              .fontColor($r('app.color.white'))
              .fontWeight(FontWeight.Bold)
          }
          .padding(12)
          .backgroundColor($r('app.color.black'))
          .borderRadius(8)
          .opacity(0.8)
          .margin({ left: 50, bottom: 24 })
        }
        .width(100)
        .height('100%')
        .position({ x: 0, y: 0 })
        .animation({
          duration: 300
        })
      }

      // 音量调节指示器
      if (this.isAdjustingVolume && !this.isLongPressing && !this.isOperationLocked) {
        Stack({ alignContent: Alignment.End }) {
          // 使用Slider组件实现更流畅的音量条
          Slider({
            value: this.isAdjustingVolume ? this.slidingVolume : this.currentVolume,
            min: 0.0,
            max: 1,
            step: 0.01,
            style: SliderStyle.InSet,
            direction: Axis.Vertical,
            reverse: true
          })
          .trackColor('#66A0A0A4')
          .blockColor(Color.Transparent)
          .selectedColor(Color.White)
          .height(200)
          .width(8)
          .margin({ right: 24, bottom: 24 })
          .enabled(false) // 禁用交互，仅用于显示

          // 音量图标和百分比
          Column() {
            // 根据音量大小显示不同的音量图标
            if ((this.isAdjustingVolume ? this.slidingVolume : this.currentVolume) <= 0.01) {
              SymbolGlyph($r('sys.symbol.speaker_slash'))
                .fontSize(20)
                .fontColor([$r('app.color.white')])
                .margin({ bottom: 10 })
            } else if ((this.isAdjustingVolume ? this.slidingVolume : this.currentVolume) <= 0.5) {
              SymbolGlyph($r('sys.symbol.speaker_wave_3'))
                .fontSize(20)
                .fontColor([$r('app.color.white')])
                .margin({ bottom: 10 })
            } else {
              SymbolGlyph($r('sys.symbol.speaker_wave_3'))
                .fontSize(20)
                .fontColor([$r('app.color.white')])
                .margin({ bottom: 10 })
            }

            Text(`${Math.round((this.isAdjustingVolume ? this.slidingVolume : this.currentVolume) * 100)}`)
              .fontSize(12)
              .fontColor($r('app.color.white'))
              .fontWeight(FontWeight.Bold)
          }
          .padding(12)
          .backgroundColor($r('app.color.black'))
          .borderRadius(8)
          .opacity(0.8)
          .margin({ right: 50, bottom: 24 })
        }
        .width(100)
        .height('100%')
        .position({ x: '100%', y: 0 })
        .translate({ x: '-100%', y: 0 })
        .animation({
          duration: 300
        })
      }

      // 长按倍速播放指示器 - 使用通用状态指示器组件
      StatusIndicator({
        visible: (this.isLongPressing && !this.isOperationLocked) || this.mIndicatorVisible,
        mainText: this.mIndicatorMainText || this.indicatorMainText,
        subText: this.mIndicatorSubText || this.indicatorSubText,
        mainTextColor: $r('app.color.white'),
        subTextColor: $r('app.color.main')
      })

      Stack() {
        SubTitleView({
          currentTime: this.currentTime,
          speed: this.speed,
          subTitleContentList: this.mSubTitleContentList,
          controller: this.mSubTitleViewController,
        }) {
        }
      }
      .position({ x: "50%", y: "70%" })
      .translate({ x: '-50%', y: 0 })
    }
    .width("100%")
    .height("100%")
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  @State systemTime: string = "";

  // 应用可以通过onStateChange接口监听组件显示/消失状态，当组件显示时建议不要销毁AVCastPicker的显示；当组件消失时，再根据业务隐藏AVCastPicker。
  private onStateChange(state: AVCastPickerState) {
    if (state == AVCastPickerState.STATE_APPEARING) {
      console.log('The picker starts showing.');
    } else if (state == AVCastPickerState.STATE_DISAPPEARING) {
      console.log('The picker finishes presenting.');
    }
  }

  updateSystemTime() {
    this.systemTime = DateUtil.getTodayStr("HH:mm");
  }
}
