import { Item } from '../../../viewmodel/response/ItemsResponse'

@Component
struct MediaStoreTypeComponent{

  build() {
    Column()
      .width("100%")
      .height("100%")
      .backgroundColor("#FFFFAA")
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

export default MediaStoreTypeComponent