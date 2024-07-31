import { PullToRefresh } from '@ohos/pulltorefresh';
import NoContentView from '../../../view/NoContentView';
import HomeController from '../controller/HomeController';

/**
 * 首页
 */
@Component
struct Home {
  @State hasData: boolean = false
  @State title: Resource | string = $r('app.string.welcome_use')
  @State isVip: boolean = true

  homeController: HomeController = new HomeController()

  // 去选择媒体服务器
  gotoSelectMediaServer: () => void = () => {
  };

  aboutToAppear(): void {
    this.homeController.refreshAll = this.refreshAll
  }

  // 刷新页面内容
  refreshAll: () => void = () => {
    console.log('=============== refreshAll')
  }

  @Builder
  noContentView() {
    Column() {
      Row() {
        Text(this.title)
          .fontWeight(600)
          .fontSize(18)
          .flexGrow(1)
        Image($r('app.media.ic_vip'))
          .autoResize(true)
          .width("20vp")
          .height("20vp")
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_light'))

      Divider()
        .height(1)
      if (this.hasData === false) {
        NoContentView({
          content: $r('app.string.no_media_sever_selected'),
          showButton: true,
          buttonText: $r('app.string.goto_select'),
          onButtonEvent: () => {
            this.gotoSelectMediaServer();
          }
        })
      }
    }
    .width("100%")
    .height("100%")
  }

  @Builder
  mainView() {
    Column() {
    }
    .width("100%")
    .height("100%")
  }

  build() {
    Column() {
      this.noContentView()
    }
    .width("100%")
  }
}

export default Home;