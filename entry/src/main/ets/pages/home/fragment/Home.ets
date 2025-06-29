import { Common } from '../../../api/Common';
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import { Global } from '../../../constants/Global';
import StringUtil from '../../../utils/StringUtil';
import NoContentView from '../../../view/NoContentView';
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
import UiUtils from '../../../utils/UiUtil';
import { ImageType } from '../../../viewmodel/enum/ImageEnum';
import Constants from '../../../constants/Constants';
import { PreferencesManager } from '@ohos/common/src/main/ets/utils/PreferencesManager';

/**
 * 首页
 */
@Component
struct Home {
  @Consume('navPathStack') navPathStack:NavPathStack;
  // 标题
  @State title: Resource | string = $r('app.string.welcome_use')
  // 当前的userId
  @State mUserId: string | undefined = undefined
  // token
  @State accessToken: string = ""
  // 选中的服务器信息
  @State serverInfo: ServerInfoData | undefined = Global.currentServerInfo
  // 媒体分类数据
  @State mediaSortResult: MediaSortResponse | null = null
  // 继续观看数据
  @State resumes: ResumesResponse | undefined = undefined
  // 分类视频 最近更新
  @State mLatestSortInfos: Record<string, LatestRecordResponse[]> = {}
  @State refreshing: boolean = false
  homeController: HomeController = new HomeController()
  private preferencesManager?: PreferencesManager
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
    this.preferencesManager = new PreferencesManager(getContext())
    this.init()
  }

  init() {
    const serverInfoStr = this.preferencesManager?.get(Constants.CURRENT_EMBY, "") as string
    if (!StringUtil.isNullStr(serverInfoStr)) {
      this.serverInfo = JSON.parse(serverInfoStr) as ServerInfoData
      Global.currentServerInfo = this.serverInfo
      this.refreshAll()
    }
  }

  // 刷新页面内容
  refreshAll: () => void = async () => {
    this.serverInfo = Global.currentServerInfo
    if (!this.serverInfo) {
      this.accessToken = ""
      this.refreshing = false
      return
    }
    if (Global.currentServerInfo?.accessToken) {
      this.accessToken = Global.currentServerInfo.accessToken
    } else {
      this.accessToken = ""
      this.refreshing = false
      return
    }
    this.title = this.serverInfo.remark as string || $r('app.string.welcome_use')
    const userInfo = this.serverInfo.user || this.serverInfo?.loginInfo?.User
    this.mUserId = userInfo?.Id
    this.refreshing = true
    Promise.all([this.getMediaSorts(Common.getUserId()), this.getResumes(Common.getUserId())]).then(() => {
      this.refreshing = false;
    }).catch((err: Object) => {
      this.refreshing = false;
    })
  }

  // 获取媒体分类
  async getMediaSorts(userId: string) {
    const response: ResponseResult = await MediaRequest.getMediaSort({
      "userId": userId
    })
    const _result = response.data as MediaSortResponse
    // 筛选出 非music 和非photo的类型
    const filteredItems = _result.Items.filter(item => item.CollectionType !== "music" && item.CollectionType !== "photo");
    _result.Items = filteredItems;
    this.mediaSortResult = _result
    this.getLatestRecordById(this.mediaSortResult.Items)
    return this.mediaSortResult
  }

  async getLatestRecordById(items: Item[]) {
    items.forEach(async item => {
      const id = item.Id
      const userId = this.mUserId || ""
      const param: LatestRequestParam = {}
      param.ParentId = id
      param.EnableImageTypes = ImageType.主要图片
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
    return this.resumes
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
    Column() {
      ForEach(this.mediaSortResult?.Items, (item: Item, index: number) => {
        Flex() {
          Text(item.Name)
        }
      })
    }
    .width("100%")
    .margin({ bottom: "20vp" })
  }

  @Builder
  mainView() {
    Refresh({ refreshing: $$this.refreshing }) {
      if (!StringUtil.isNullStr(this.accessToken)) {
        Scroll() {
          Column() {
            if (this.mediaSortResult) {
              MediaSortComponent({ mediaSortResult: this.mediaSortResult })
            }
            if (this.resumes?.Items && this.resumes?.Items?.length > 0) {
              ResumesRecordComponent({ resumes: this.resumes })
            }
            if ((this.mediaSortResult?.TotalRecordCount || 0) > 0) {
              ForEach(this.mediaSortResult?.Items, (item: Item, index: number) => {
                if (this.mLatestSortInfos[item.Id]?.length > 0) {
                  LatestRecordComponent({ title: item.Name, infos: this.mLatestSortInfos[item.Id] })
                    .margin({ bottom: "10vp" })
                } else {
                  Row()
                }
              })
            }
          }
          .width("100%")
        }.width("100%")
        .scrollBar(BarState.Off)
      } else {
        this.noContentView()
      }
    }
    .onStateChange((refreshStatus: RefreshStatus) => {
      console.info('Refresh onStatueChange state is ' + refreshStatus)
    })
    .onOffsetChange((value: number) => {
      console.info('Refresh onOffsetChange offset:' + value)
    })
    .onRefreshing(() => {
      if (this.accessToken === "") {
        UiUtils.toast("还未登录服务器")
        this.refreshing = false
        return;
      }
      this.refreshAll()
    })
    .refreshOffset(64)
    .pullToRefresh(true)
  }

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontWeight(600)
          .fontSize(18)
          .flexGrow(1)
        SymbolGlyph($r('sys.symbol.magnifyingglass'))
          .fontSize(18)
          .fontColor([$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pushPathByName('SearchPage', null)
          })
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_main'))

      Divider()
        .height(1)
        .color($r('sys.color.ohos_id_color_button_divider'))
      Column() {
        this.mainView()
      }.width("100%").layoutWeight(1)
      .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
    .width("100%")
    .justifyContent(FlexAlign.Start)
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}

export default Home;
