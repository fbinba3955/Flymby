import { Item } from '../../../viewmodel/response/ItemsResponse'

@Component
struct MediaStoreFolderComponent{

  build() {
    Column()
      .width("100%")
      .height("100%")
      .backgroundColor("#AAFFAA")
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

export default MediaStoreFolderComponent