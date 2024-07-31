import { Common } from '../../../api/Common';
import { Global } from '../../../constants/Global';
import StringUtil from '../../../utils/StringUtil';
import NoContentView from '../../../view/NoContentView';
import HomeController from '../controller/HomeController';

/**
 * 首页
 */
@Component
struct Home {
  @State title: Resource | string = $r('app.string.welcome_use')
  @State isVip: boolean = false
  @State accessToken: string = ""
  @State serverInfo: Object = Global.currentServerInfo

  homeController: HomeController = new HomeController()

  // 去选择媒体服务器
  gotoSelectMediaServer: () => void = () => {
  };

  aboutToAppear(): void {
    this.homeController.refreshAll = this.refreshAll
  }

  // 刷新页面内容
  refreshAll: () => void = () => {
    this.serverInfo = Global.currentServerInfo
    if (Common.embyAccessToken) {
      this.accessToken = Common.embyAccessToken
    }
    console.log('=============== refreshAll')
  }

  @Builder
  noContentView() {
    Column() {
      NoContentView({
        content: $r('app.string.no_media_sever_selected'),
        showButton: true,
        buttonText: $r('app.string.goto_select'),
        onButtonEvent: () => {
          this.gotoSelectMediaServer();
        }
      })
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
      if (!StringUtil.isNullStr(this.accessToken)) {
        this.mainView()
      } else {
        this.noContentView()
      }
    }
    .width("100%")
  }
}

export default Home;