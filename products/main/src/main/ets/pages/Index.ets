import { SymbolGlyphModifier, window } from '@kit.ArkUI'
import { CommonStyles } from '../styles/CommonStyles'
import Servers from './home/fragment/Servers'
import HomeController from '../controller/HomeController'
import Collection from './home/fragment/Collection'
import Setting from './home/fragment/Setting'
import Home from './home/fragment/Home'
import { Logger } from '@ohos/common'
import { resourceManager } from '@kit.LocalizationKit'
import DeviceUtil from '../utils/DeviceUtil'
import { bundleManager, common } from '@kit.AbilityKit'
import PrivateDialogView from '../view/Dialog/PrivateDialogView'
import { PreferencesManager } from '../utils/PreferencesManager'

interface tabItem {
  value: string,
  icon: Resource,
}

@Entry
@Component
struct Index {

  @Provide('navPathStack') navPathStack:NavPathStack = new NavPathStack();
  @Provide('bundleInfo') bundleInfo: bundleManager.BundleInfo | undefined = undefined

  @State currentIndex: number = 0
  @State isScreenVertical: boolean = true; // 竖屏
  private controller: TabsController = new TabsController()
  private homeController: HomeController = new HomeController()

  mWindow: window.Window | undefined = undefined
  private preferencesManager?: PreferencesManager
  privateDialogController: CustomDialogController | null = new CustomDialogController({
    builder: PrivateDialogView({
      cancel: () => {
        this.privateDialogController?.close()
        const applicationContext = getContext(this).getApplicationContext()
        applicationContext.killAllProcesses()
      },
      confirm: () => {
        this.preferencesManager?.put("privateHasShow", "1")
        this.preferencesManager?.flush()
        this.privateDialogController?.close()
      },
      gotoPrivate: () => {
        const params: Record<string, Object> = {
          "url": "https://www.wzhi.top/?id=28",
        }
        this.navPathStack?.pushPathByName('WebViewPage', params)
        this.privateDialogController?.close()
      }
    }),
    autoCancel: false,
    onWillDismiss: (dismissDialogAction: DismissDialogAction)=> {

    }
  })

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
  }

  changeTabIndex: (tabIndex: number) => void =
    (tabIndex) => {
      this.currentIndex = tabIndex
    }

  initWindowEvent() {
    this.isScreenVertical = getContext().resourceManager.getConfigurationSync().direction  === resourceManager.Direction.DIRECTION_VERTICAL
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
        .fontColor(this.currentIndex === index ? ['#007DFF'] : ['#000'])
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
            }.tabBar(this.tabBuilder(1, '服务器', $r('sys.symbol.discover_fill')))

            TabContent() {
              Collection()
            }.tabBar(this.tabBuilder(2, '收藏', $r('sys.symbol.heart_fill')))

            TabContent() {
              Setting()
            }.tabBar(this.tabBuilder(3, '我的', $r('sys.symbol.person_crop_circle_fill')))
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
          .onChange((index: number) => {
            this.currentIndex = index
          })
          .width('100%')
          .height('100%')
          .margin({ top: 0 })
          .backgroundColor('#F1F3F5')
          .animationMode(AnimationMode.NO_ANIMATION)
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
            this.privateDialogController?.open()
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