import HomeController from '../../../controller/HomeController'
import Collection from '../fragment/Collection'
import Home from '../fragment/Home'
import Servers from '../fragment/Servers'
import Setting from '../fragment/Setting'

@Component
struct HomeTabsComponent {
  @State currentIndex: number = 0
  @State fontColor: string = '#182431'
  @State selectedFontColor: string = '#007DFF'
  private controller: TabsController = new TabsController()
  private homeController: HomeController = new HomeController()

  changeTabIndex: (tabIndex: number) => void =
    (tabIndex) => {
      this.currentIndex = tabIndex
    }

  @Builder
  tabBuilder(index: number, name: string, icon: Resource) {
    Column() {
      SymbolGlyph(icon)
        .fontColor(this.currentIndex === index ? ['#007DFF'] : ['#000'])
        .fontSize(20)
      Text(name)
        .fontColor(this.currentIndex === index ? this.selectedFontColor : this.fontColor)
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
    Tabs({ barPosition: BarPosition.Start, index: this.currentIndex, controller: this.controller }) {
      TabContent() {
        Home({gotoSelectMediaServer: () => {
          this.currentIndex = 1;
        }, homeController: this.homeController})
      }.tabBar(this.tabBuilder(0, '首页', $r('sys.symbol.house_fill')))

      TabContent() {
        Servers({
          gotoHome: () => {
            this.currentIndex = 0;
            this.homeController.refreshAll()
          }
        })
      }.tabBar(this.tabBuilder(1, '服务器', $r('sys.symbol.discover_fill')))

      TabContent() {
        Collection()
      }.tabBar(this.tabBuilder(2, '收藏', $r('sys.symbol.heart_fill')))

      TabContent() {
        Setting()
      }.tabBar(this.tabBuilder(3, '设置', $r('sys.symbol.person_crop_circle_fill')))
    }
    .vertical(false)
    .barPosition(BarPosition.End)
    .barMode(BarMode.Fixed)
    .barWidth('100%')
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
  }
}

export default HomeTabsComponent;