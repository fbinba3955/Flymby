
import LoadingDialogView from '../../../view/Dialog/LoadingDialogView'
import MediaStoreAllComponent from '../component/MediaStoreAllComponent'
import MediaStoreTypeComponent from '../component/MediaStoreTypeComponent'
import { window } from '@kit.ArkUI'
import UiUtils from '../../../utils/UiUtil'
import MediaStoreFolderComponent, { Controller } from '../component/MediaStoreFolderComponent'

@Builder
export function MediaStorePageBuilder(name: string, param: Object) {
  MediaStorePage({ param: param as Record<string, Object> })
}


@Component
struct MediaStorePage {

  build() {
    NavDestination(){
      Column() {
        Tabs({ barPosition: BarPosition.Start, index: this.currentTabIndex, controller: this.controller }) {
          TabContent() {
            MediaStoreAllComponent({
              mParentId: this.mParentId,
            })
          }.tabBar(this.tabBuilder(0, '全部'))
          TabContent() {
            MediaStoreTypeComponent({
              mParentId: this.mParentId,
            })
          }.tabBar(this.tabBuilder(1, '类型'))
          TabContent() {
            MediaStoreFolderComponent({
              controller: this.folderController,
            })
          }.tabBar(this.tabBuilder(2, '文件夹'))
        }
        .barWidth('100%')
        .barHeight(40)
        .width('100%')
        .height("100%")
        .divider({
          strokeWidth: '1px'
        })
        .backgroundColor($r('app.color.background_main'))
        .onChange((index: number) => {
          // 只要是标签切换，就把文件夹队列设置为第一个
          this.folderParentIds = [this.mParentId]
          this.currentTabIndex = index  // 监听索引index的变化，实现页签内容的切换。
        })
        .animationMode(AnimationMode.ACTION_FIRST)
        .animationDuration(300)
      }
      .width("100%")
      .height("100%")
    }
    .title(this.mTitle)
    .onShown(() => {
      UiUtils.setWindowNormal(this.mWindow)
    })
    .onWillAppear(() => {
      this.mWindow = UiUtils.getCurrentWindow(getContext(this))
      this.mParentId = this.param['ParentId'] as string
      this.folderParentIds = [this.mParentId]
      this.mTitle = this.param['ParentName'] as string
    })
    .onAppear(() => {
      this.init()
    })
    .onDisAppear(() => {
      this.folderParentIds = []
    })
    .onBackPressed(() => {
      if (this.folderParentIds.length > 1) {
        // 删除folderParentIds的最后一个元素
        this.folderParentIds.pop()
        this.folderController?.init()
        return true
      } else {
        return false
      }
    })
  }

  @Builder
  tabBuilder(index: number, name: string) {
    Column() {
      Column(){
        Text(name)
          .fontSize(14)
          .fontColor(this.currentTabIndex === index ? $r('app.color.main') : $r('app.color.text_main'))
          .fontWeight(this.currentTabIndex === index ? 500 : 100)
          .id(index.toString())
          .margin({bottom: 5})
        Divider()
          .strokeWidth(2)
          .color($r('app.color.main'))
          .opacity(this.currentTabIndex === index ? 1 : 0)
          .width(20)
      }
    }.width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  // 文件夹id存放
  @LocalStorageLink("folderParentIds") folderParentIds: string[] = []

  mWindow: window.Window | undefined = undefined
  param: Record<string, Object> = {}
  @State mTitle: string = ''
  @State mParentId: string = ''
  @State currentTabIndex: number = 0
  private controller: TabsController = new TabsController()
  private folderController: Controller = new Controller()

  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  init() {
  }

}
