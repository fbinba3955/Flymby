import { MediaRequest } from '../../../api/emby/MediaRequest'
import ResponseResult from '../../../api/ResponseResult'
import UiUtils from '../../../utils/UiUtil'
import LoadingDialogView from '../../../view/Dialog/LoadingDialogView'
import { SortType } from '../../../viewmodel/enum/SortType'
import { Item, ItemsResponse } from '../../../viewmodel/response/ItemsResponse'

@Builder
export function MediaStorePageBuilder(name: string, param: Object) {
  MediaStorePage({ param: param as Record<string, Object> })
}


@Component
struct MediaStorePage {

  build() {
    NavDestination(){
      Column() {
        Text('MediaStorePage')
        Text('ParentId: ' + this.mParentId)
        Text('ParentName: ' + this.mTitle)
      }
    }
    .title(this.mTitle)
    .onWillAppear(() => {
      this.mParentId = this.param['ParentId'] as string
      this.mTitle = this.param['ParentName'] as string
    })
    .onAppear(() => {
      this.init()
    })
  }



  param: Record<string, Object> = {}
  @State mPageStartIndex: number  = 0
  @State mParentId: string = ''
  @State mItems: Item[] | undefined = undefined
  @State mTitle: string = ''

  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  init() {
    this.doGetItems()
  }

  async doGetItems() {
    this.loadingController.open()
    const requestParams: Record<string, string> = {}
    requestParams['SortBy'] = SortType.DateLastContentAdded.toString()
    requestParams['SortOrder'] = 'Descending'
    requestParams['ParentId'] = this.mParentId || ''
    requestParams['Limit'] = 30 + ""
    requestParams['Recursive'] = true + ""
    requestParams['Fields'] = 'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,OfficialRating'
    requestParams['StartIndex'] = this.mPageStartIndex + ""
    requestParams['EnableImageTypes'] = 'Primary,Backdrop,Thumb,Banner'
    requestParams['EnableUserData'] = true + ""
    requestParams['ImageTypeLimit'] = "1"
    requestParams['IncludeItemTypes'] = 'Movie,Series'
    const response: ResponseResult = await MediaRequest.getItemsByOption(requestParams)
    this.loadingController.close()
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      throw new Error("获取剧集集数失败")
    }
    return (response?.data as ItemsResponse)?.Items
  }
}