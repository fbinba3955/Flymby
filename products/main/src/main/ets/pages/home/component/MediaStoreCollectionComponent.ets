import { MediaRequest } from '../../../api/emby/MediaRequest'
import ResponseResult from '../../../api/ResponseResult'
import UiUtils from '../../../utils/UiUtil'
import { SortType } from '../../../viewmodel/enum/SortType'
import { Item, ItemsResponse } from '../../../viewmodel/response/ItemsResponse'

@Component
struct MediaStoreCollectionComponent{

  build() {
    Column()
      .width("100%")
      .height("100%")
      .backgroundColor("#FFAAFF")
  }


  param: Record<string, Object> = {}
  @State mPageStartIndex: number  = 0
  @Prop mParentId: string = ''
  @State mItems: Item[] | undefined = undefined
  loadingController: CustomDialogController | undefined = undefined

  aboutToAppear(): void {
    this.init()
  }

  init() {
  }


}

export default MediaStoreCollectionComponent