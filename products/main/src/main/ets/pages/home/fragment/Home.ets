import { Common } from '../../../api/Common';
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import { Global } from '../../../constants/Global';
import StringUtil from '../../../utils/StringUtil';
import NoContentView from '../../../view/NoContentView';
import { LatestRecordsResponse } from '../../../viewmodel/home/LatestRecordResponse';
import { Item, MediaSortResponse } from '../../../viewmodel/home/MediaSortResponse';
import { ServerInfoData } from '../../../viewmodel/ServerInfoData';
import ResumesRecordComponent from '../component/ResumesComponent';
import MediaSortComponent from '../component/MediaSortComponent';
import HomeController from '../../../controller/HomeController';
import { ResumesResponse } from '../../../viewmodel/home/ResumesResponse';
import { LatestRequestParam } from '../../../viewmodel/request/LatestRequestParam';
import { LatestRecordResponse } from '../../../viewmodel/response/LatestRecordResponse';
import LatestRecordComponent from '../component/LatestRecordComponent';
import { LoadingDialog } from '@ohos.arkui.advanced.Dialog';
import LoadingController from '../../../controller/LoadingController';

/**
 * 首页
 */
@Component
struct Home {
  // 标题
  @State title: Resource | string = $r('app.string.welcome_use')
  // 是否是vip
  @State isVip: boolean = false
  // 当前的userId
  @State mUserId: string | undefined = undefined
  // token
  @State accessToken: string = ""
  // 选中的服务器信息
  @State serverInfo: ServerInfoData = Global.currentServerInfo
  // 媒体分类数据
  @State mediaSortResult: MediaSortResponse | null = null
  // 继续观看数据
  @State resumes: ResumesResponse | undefined = undefined
  // 分类视频 最近更新
  @State mLatestSortInfos: Record<string, LatestRecordResponse[]> = {}
  homeController: HomeController = new HomeController()

  dialogControllerProgress: CustomDialogController = new CustomDialogController({
    builder: LoadingDialog({
      content: '加载中...',
    }),
  })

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
    this.mUserId = userInfo["Id"] as string
    this.dialogControllerProgress.open()
    await this.getMediaSorts(this.mUserId)
    await this.getResumes(this.mUserId)
    this.dialogControllerProgress.close()
    console.log('=============== refreshAll', JSON.stringify(this.mediaSortResult))
  }

  // 获取媒体分类
  async getMediaSorts(userId: string) {
    const response: ResponseResult = await MediaRequest.getMediaSort({
      "userId": userId
    })
    this.mediaSortResult = response.data as MediaSortResponse
    this.getLatestRecordById(this.mediaSortResult.Items)
  }

  async getLatestRecordById(items: Item[]) {
    items.forEach(async item => {
      const id = item.Id
      const userId = this.mUserId || ""
      const param: LatestRequestParam = {}
      param.ParentId = id
      param.EnableImageTypes = "Primary"
      param.Fields = "PrimaryImageAspectRatio"
      param.Limit = 15
      param.GroupItems = true
      const response: ResponseResult = await MediaRequest.getLatestRecords(param, userId);
      if (response.errorCode === 0) {
        this.mLatestSortInfos[id] = response.data as LatestRecordResponse[]
      }
    });
  }

  // 获取最近播放记录
  async getResumes(userId: string) {
    const response: ResponseResult = await MediaRequest.getResumes({
      "userId": userId,
      "MediaTypes": "Video",
      "Limit": 20,
    })
    this.resumes = response.data as ResumesResponse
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
  latestRecordView() {
    Column(){
      ForEach(this.mediaSortResult?.Items, (item: Item, index: number)  => {
        Flex(){
          Text(item.Name)
        }
      })
    }
    .width("100%")
    .margin({bottom: "20vp"})
  }

  @Builder
  mainView() {
    Scroll() {
      Column() {
        if (this.mediaSortResult) {
          MediaSortComponent({ mediaSortResult: this.mediaSortResult })
        }
        if (this.resumes) {
          ResumesRecordComponent({ resumes: this.resumes })
        }
        if ((this.mediaSortResult?.TotalRecordCount || 0) > 0) {
          ForEach(this.mediaSortResult?.Items, (item: Item, index: number) => {
            LatestRecordComponent({title: item.Name, infos: this.mLatestSortInfos[item.Id]})
              .margin({bottom: "10vp"})
          })
        }
      }
      .width("100%")
    }.width("100%")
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
    .justifyContent(FlexAlign.Start)
  }
}

export default Home;