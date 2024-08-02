import { Common } from '../../../api/Common';
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import { Global } from '../../../constants/Global';
import StringUtil from '../../../utils/StringUtil';
import NoContentView from '../../../view/NoContentView';
import { MediaSortResponse } from '../../../viewmodel/home/MediaSortResponse';
import { ServerInfoData } from '../../../viewmodel/ServerInfoData';
import ContinuePlayComponent from '../component/ContinuePlayComponent';
import MediaSortComponent from '../component/MediaSortComponent';
import HomeController from '../controller/HomeController';

/**
 * 首页
 */
@Component
struct Home {
  @State title: Resource | string = $r('app.string.welcome_use')
  @State isVip: boolean = false
  @State accessToken: string = ""
  @State serverInfo: ServerInfoData = Global.currentServerInfo

  @State mediaSortResult: MediaSortResponse | null = null

  homeController: HomeController = new HomeController()

  // 去选择媒体服务器
  gotoSelectMediaServer: () => void = () => {
  };

  aboutToAppear(): void {
    this.homeController.refreshAll = this.refreshAll
  }

  // 刷新页面内容
  refreshAll: () => void = async () => {
    this.serverInfo = Global.currentServerInfo
    if (Common.embyAccessToken) {
      this.accessToken = Common.embyAccessToken
    } else {
      return
    }
    this.title = this.serverInfo.remark as string || $r('app.string.welcome_use')
    const loginInfo = this.serverInfo.loginInfo as Record<string, Object>
    const userInfo = loginInfo["User"] as Record<string, Object>
    const userId = userInfo["Id"] as string
    // 获取媒体分类
    const response: ResponseResult = await MediaRequest.getMediaSort({
      "userId": userId
    })
    this.mediaSortResult = response.data as MediaSortResponse
    console.log('=============== refreshAll', JSON.stringify(this.mediaSortResult))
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
      if (this.mediaSortResult) {
        MediaSortComponent({mediaSortResult: this.mediaSortResult})
      }
      ContinuePlayComponent()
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
        if (this.isVip) {
          Image($r('app.media.ic_vip'))
            .autoResize(true)
            .width("20vp")
            .height("20vp")
        }
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_main'))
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