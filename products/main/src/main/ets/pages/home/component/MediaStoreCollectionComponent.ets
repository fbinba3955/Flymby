import { MediaRequest } from '../../../api/emby/MediaRequest'
import ResponseResult from '../../../api/ResponseResult'
import UiUtils from '../../../utils/UiUtil'
import { SortType } from '../../../viewmodel/enum/SortType'
import { Item, ItemsResponse } from '../../../viewmodel/response/ItemsResponse'

@Component
struct MediaStoreCollectionComponent {
  build() {
    Column() {
      Image($r('app.media.img_developing'))
        .height("50%")
        .objectFit(ImageFit.Cover)
        .borderRadius("5vp")
        .margin({ bottom: "5vp", top: "50vp" })
    }
    .width("100%")
    .height("100%")
  }

  param: Record<string, Object> = {}
  @State mPageStartIndex: number = 0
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