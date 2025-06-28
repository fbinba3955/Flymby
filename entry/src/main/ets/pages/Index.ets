import { SymbolGlyphModifier, window } from '@kit.ArkUI'
import { CommonStyles } from '../styles/CommonStyles'
import Servers from './home/fragment/Servers'
import HomeController from '../controller/HomeController'
import Setting from './home/fragment/Setting'
import Home from './home/fragment/Home'
import { Logger } from '@ohos/common'
import { resourceManager } from '@kit.LocalizationKit'
import DeviceUtil from '../utils/DeviceUtil'
import { bundleManager, common, ConfigurationConstant } from '@kit.AbilityKit'
import { PreferencesManager } from '../utils/PreferencesManager'
import { ServerInfoData } from '../viewmodel/ServerInfoData'
import Constants from '../constants/Constants'
import { AudioBookShelfLoginInfo } from './audiobookshelf/model/AudioBookShelfLoginInfo'
import { Global } from '../constants/Global'
import StringUtil from '../utils/StringUtil'
import { DialogHelper, Orientation } from '@pura/harmony-dialog'

interface tabItem {
  value: string,
  icon: Resource,
}

@Entry
@Component
struct Index {
  @Provide('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Provide('bundleInfo') bundleInfo: bundleManager.BundleInfo | undefined = undefined
  @State currentIndex: number = 0
  @State isScreenVertical: boolean = true; // 竖屏
  @State privateShow: boolean = false // 隐私协议弹窗
  private controller: TabsController = new TabsController()
  private homeController: HomeController = new HomeController()
  mWindow: window.Window | undefined = undefined
  private preferencesManager?: PreferencesManager

  @StorageLink(Constants.CURRENT_SERVICE) currentService: string = Constants.EMBY // 当前服务，默认是emby
  @StorageLink(Constants.EMBY_SERVERS) embyList: ServerInfoData[] = [] // Emby服务器列表
  @StorageLink(Constants.ABS_SERVERS) absList: AudioBookShelfLoginInfo[] = [] // abs服务器列表

  aboutToAppear(): void {
    let context = getContext(this) as common.UIAbilityContext
    this.mWindow = context.windowStage.getMainWindowSync()
    this.preferencesManager = new PreferencesManager(getContext())
    this.init()
    this.initWindowEvent() // 横竖屏切换，先不注册，监听事件有问题
  }

  onPageDisplay(visible: boolean): void {
    if (visible) {
      this.mWindow?.setWindowLayoutFullScreen(false)
      this.mWindow?.setPreferredOrientation(window.Orientation.UNSPECIFIED)
      this.mWindow?.setSpecificSystemBarEnabled("navigationIndicator", true)
      this.mWindow?.setSpecificSystemBarEnabled("status", true)
    }
  }

  init() {
    DeviceUtil.getWindowCutoutAvoidArea(getContext(this))
    this.bundleInfo = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
    this.preferencesManager = new PreferencesManager(getContext())
    // 设置显示模式
    const displayMode = this.preferencesManager?.get("displayIndex", ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT) as number
    getContext() .getApplicationContext().setColorMode(displayMode)
    this.initDialog()
    this.initServers()
    // 播放器，如果历史选择的是1，修改为0
    const playerIndex = this.preferencesManager?.get("playerIndex", 0) as number
    if (playerIndex === 1) {
      this.preferencesManager?.put("playerIndex", 0)
      this.preferencesManager?.flush()
    }
  }

  initServers() {
    this.preferencesManager = new PreferencesManager(getContext())
    // 初始化设置服务类型
    if (this.preferencesManager?.has(Constants.CURRENT_SERVICE)) {
      this.currentService = this.preferencesManager?.get(Constants.CURRENT_SERVICE, Constants.EMBY) as string
    } else {
      this.currentService = Constants.EMBY
    }
    // 初始化已有的服务列表
    if (this.preferencesManager?.has("serverList")) {
      this.embyList = JSON.parse(this.preferencesManager?.get("serverList", "") as string) as ServerInfoData[]
    }
    if (this.preferencesManager?.has("absList")) {
      this.preferencesManager?.has("absList")
      this.absList = JSON.parse(this.preferencesManager?.get("absList", "") as string) as AudioBookShelfLoginInfo[]
    }
    // 如果当前默认服务为Emby
    if (this.currentService === 'emby') {
      const serverInfoStr = this.preferencesManager?.get(Constants.CURRENT_EMBY, "") as string
      if (!StringUtil.isNullStr(serverInfoStr)) {
        Global.currentServerInfo = JSON.parse(serverInfoStr) as ServerInfoData
      }
    }
  }

  initDialog() {
    DialogHelper.setDefaultConfig((config) => {
      config.autoCancel = false; //点击遮障层时，是否关闭弹窗，true表示关闭弹窗。
      config.backCancel = false; //点击返回键或手势返回时，是否关闭弹窗；实现onWillDismiss函数时，该参数不起作用。
      config.actionCancel = true; //点击操作按钮时，是否关闭弹窗。false表示不关闭弹窗。
      config.alignment = DialogAlignment.Center; //弹窗的对齐方式。
      config.offset = { dx: 0, dy: 0 }; //弹窗相对alignment所在位置的偏移量。默认值：{ dx: 0, dy: 0 }
      config.maskColor = 0x11000000; //自定义蒙层颜色。默认值 0x33000000
      config.backgroundColor = Color.White; //弹窗背板颜色。默认值：Color.White
      config.backgroundBlurStyle = BlurStyle.NONE; //弹窗背板模糊材质
      config.cornerRadius = 35; //设置背板的圆角半径。可分别设置4个圆角的半径。
      // config.maskRect={ x: 'auto', y: 'auto', width: 'auto', height: 'auto' };

      config.title = "温馨提示"; //弹框标题
      config.primaryButton = "取消"; //弹框左侧按钮。
      config.secondaryButton = "确定"; //弹框右侧按钮。
      config.imageRes = undefined; //TipsDialog用到，展示的图片。
      config.imageSize = { width: '64vp', height: '64vp' }; //TipsDialog用到，自定义图片尺寸。默认值：64*64vp

      config.loading_loadSize = 30; //加载动画或进度条的大小
      config.loading_loadColor = Color.White; //加载动画或进度条的颜色
      config.loading_content = ''; //加载动画的提示文字
      config.loading_fontSize = 12; //文字大小
      config.loading_fontColor = Color.White; //文字颜色
      config.loading_marginTop = 10; //文字与动画的间距
      config.loading_padding = {top: 15, bottom: 15, right: 30, left: 30}
      config.loading_backgroundColor = '#AA000000'; //背景颜色，八位色值前两位为透明度
      config.loading_borderRadius = 6; //背景圆角

      config.toast_fontSize = 16; //文字大小
      config.toast_fontColor = Color.White; //文字颜色
      config.toast_backgroundColor = '#CC56D866'; //背景颜色，建议八位色值前两位为透明度
      config.toast_borderRadius = 8; //背景圆角
      config.toast_padding = { left: 16, right: 16, top: 12, bottom: 12 }; //Padding
      config.toast_imageSize = { width: 45, height: 45 }; //Tip图片尺寸。默认值：45*45vp
      config.toast_duration = 1500; //显示时长(1500ms-10000ms)
      config.toast_durationLong = 5000; //显示时长
    });
  }

  changeTabIndex: (tabIndex: number) => void =
    (tabIndex) => {
      this.currentIndex = tabIndex
    }

  initWindowEvent() {
    this.isScreenVertical =
      getContext().resourceManager.getConfigurationSync().direction === resourceManager.Direction.DIRECTION_VERTICAL
    window.getLastWindow(getContext(this)).then(window => {
      window.on("windowSizeChange", size => {
        Logger.info("index windowSizeChange", size.width + ":" + size.height)
        if (size.width > size.height) { // 横屏
          this.isScreenVertical = false
        } else {
          this.isScreenVertical = true
        }
      })
    })
  }

  @Builder
  tabBuilder(index: number, name: string, icon: Resource) {
    Column() {
      SymbolGlyph(icon)
        .fontColor(this.currentIndex === index ? [$r('app.color.main')] : [$r('app.color.text_main')])
        .fontSize(20)
      Text(name)
        .fontColor(this.currentIndex === index ? $r('app.color.main') : $r('app.color.text_main'))
        .fontSize(12)
        .fontWeight(this.currentIndex === index ? 600 : 400)
        .margin({ top: 5, bottom: 0 })
    }
    .width('100%')
    .padding(0)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  privateViewBuilder() {
    Column() {
      Column() {
        Text($r('app.string.info_protect'))
          .fontColor($r('app.color.text_main'))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
        Text() {
          Span('欢迎使用Flymby，我们非常重视您的隐私保护，我们将严格遵守相关法律法规，保护您的个人信息安全。请仔细阅读《')
            .fontSize(12)
            .fontColor($r('app.color.text_main'))
          Span('隐私政策').fontColor(Color.Blue).fontSize(12)
            .onClick(() => {
              const params: Record<string, Object> = {
                "url": "https://www.wzhi.top/privacy/",
              }
              this.navPathStack?.pushPathByName('WebViewPage', params)
            })
          Span('》了解我们的隐私保护措施。若您对隐私政策有任何疑问，可以通过freedomnanjing@gmail.com联系我们。若同意，请点击“同意”继续使用我们的服务。若不同意，您将无法使用我们的服务。')
            .fontSize(12)
            .fontColor($r('app.color.text_main'))
        }
        .fontSize(12)
        .fontColor($r('app.color.text_main'))
        .margin({ top: 20 })

        Row() {
          Button() {
            Text($r('app.string.disagree'))
              .fontSize(12)
              .fontColor($r('app.color.text_light'))
          }
          .onClick(() => {
            const applicationContext = getContext(this).getApplicationContext()
            applicationContext.killAllProcesses()
          })
          .width(65)
          .buttonStyle(ButtonStyleMode.NORMAL)
          .margin({ right: 10 })
          .padding({
            top: 10,
            bottom: 10,
            left: 20,
            right: 20
          })

          Button() {
            Text($r('app.string.agree'))
              .fontSize(12)
              .fontColor($r('app.color.text_light'))
          }
          .onClick(() => {
            this.preferencesManager?.put("privateHasShow", "1")
            this.preferencesManager?.flush()
            this.privateShow = false
          })
          .width(65)
          .buttonStyle(ButtonStyleMode.EMPHASIZED)
          .padding({
            top: 10,
            bottom: 10,
            left: 20,
            right: 20
          })
        }
        .margin({ top: 20 })
      }
      .backgroundColor($r('app.color.background_main'))
      .borderRadius(10)
      .width("70%")
      .padding(30)
      .shadow({ radius: 10, color: $r("app.color.background_tip"), offsetX: 5, offsetY: 5 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#33000000')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Navigation(this.navPathStack) {
        Stack() {
          Tabs({ barPosition: BarPosition.Start, index: this.currentIndex, controller: this.controller }) {
            TabContent() {
              Home({
                gotoSelectMediaServer: () => {
                  this.currentIndex = 1;
                }, homeController: this.homeController
              })
            }.tabBar(this.tabBuilder(0, '首页', $r('sys.symbol.house_fill')))

            TabContent() {
              Servers({
                gotoHome: () => {
                  this.currentIndex = 0;
                  this.homeController.refreshAll()
                },
                refreshHome: () => {
                  this.homeController.refreshAll()
                }
              })
            }.tabBar(this.tabBuilder(1, '服务', $r('sys.symbol.discover_fill')))

            // TabContent() {
            //   Collection()
            // }.tabBar(this.tabBuilder(2, '收藏', $r('sys.symbol.heart_fill')))

            TabContent() {
              Setting()
            }.tabBar(this.tabBuilder(2, '我的', $r('sys.symbol.person_crop_circle_fill')))
          }
          .vertical(!this.isScreenVertical)
          .barPosition(this.isScreenVertical ? BarPosition.End : BarPosition.Start)
          .barMode(BarMode.Fixed)
          .barWidth(this.isScreenVertical ? '100%' : "auto")
          .barHeight(this.isScreenVertical ? "auto" : "100%")
          .divider({
            strokeWidth: 1
          })
          .barOverlap(false)
          .scrollable(false)
          .onChange((index: number) => {
            this.currentIndex = index
          })
          .width('100%')
          .height('100%')
          .margin({ top: 0 })
          .backgroundColor($r('app.color.background_main'))
          .animationMode(AnimationMode.NO_ANIMATION)
          if (this.privateShow) {
            // 隐私协议声明部分
            this.privateViewBuilder()
          }
        }.width('100%')
        .layoutWeight(1)
      }
      .hideTitleBar(true)
      .hideBackButton(true)
      .mode(NavigationMode.Stack)
      .navBarWidth(700)
      .onNavBarStateChange(visible => {
        if (visible) {
          const privateHasShow = this.preferencesManager?.get("privateHasShow", "0") as string
          if (privateHasShow === "0") {
            this.privateShow = true
          }
          // 用这个方法来监听首页展示与隐藏
          this.onPageDisplay(visible)
        }
      })
    }
    .width("100%")
    .height("100%")
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}
