import { CommonRequest } from '../../../api/emby/CommonRequest'
import { MediaRequest } from '../../../api/emby/MediaRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import to from '../../../utils/to'
import UiUtils from '../../../utils/UiUtil'
import { ImageType } from '../../../viewmodel/enum/ImageEnum'
import { GenresRequest } from '../../../viewmodel/request/GenresRequest'
import { GenresResponse, Item } from '../../../viewmodel/response/GenresResponse'

@Component
struct MediaStoreTypeComponent{

  build() {
    Column() {
      Row() {
        Text('共 ' + this.mTotalCount + '项')
          .fontSize(12)
          .fontColor($r('app.color.text_tip'))
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
      .height(40)
      .padding({ left: 5, right: 5 })

      Refresh({ refreshing: $$this.refreshing }) {
        Grid(this.scroller) {
          ForEach(this.mGenresItems, (item: Item, index) => {
            GridItem() {
              this.ItemView(item)
            }
          })
        }
        .columnsGap(5)
        .rowsGap(5)
        .columnsTemplate('repeat(auto-fit, 110)')
        .width('100%')
        .backgroundColor($r('app.color.background_main'))
        .padding({
          top: 0,
          bottom: 50,
          right: 5,
          left: 5
        })
        .scrollBar(BarState.Off)
      }
      .onRefreshing(() => {
        this.mTotalCount = 9999
        this.mItemStartIndex = 0
        this.init()
      })
      .refreshOffset(64)
      .pullToRefresh(true)
    }
    .width("100%")
    .height("100%")
    .backgroundColor($r('app.color.background_main'))
  }

  @Builder
  ItemView(item: Item) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image(CommonRequest.getImageUrlById(CommonRequest.createImageUrlParams(item.Id + "", 200,
          ImageType.主要图片)))// 直接加载网络地址，请填写一个具体的网络图片地址
          .alt($r('app.media.ic_no_image_9_16'))// 使用alt，在网络图片加载成功前使用占位图
          .height(160)
          .width("100%")
          .objectFit(ImageFit.Cover)
          .autoResize(true)
          .backgroundColor($r('app.color.bg_placeholder'))
          .borderRadius("5vp")
          .margin({ bottom: "5vp" })
      }

      Text(item.Name)
        .fontSize("10fp")
        .fontColor($r('app.color.text_main'))
        .margin({left: 3, right: 3})
        .width("100%")
        .maxLines(1)
    }
    .alignItems(HorizontalAlign.Start)
    .clickEffect(CommonStyles.itemClickEffect)
    .width(110)
    .onClick(() => {
      const params: Record<string, Object> = {
        "ParentId": this.mParentId + "",
        "Title": item.Name + "",
        "genresIds": item.Id + ''
      }
      this.navPathStack?.pushPathByName('OneGenresDetailPage', params)
    })
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  param: Record<string, Object> = {}
  @State mPageStartIndex: number  = 0
  @Prop mParentId: string = ''
  loadingController: CustomDialogController | undefined = undefined
  scroller: Scroller = new Scroller()
  @State refreshing: boolean = false
  @State mItemStartIndex: number = 0
  @State mTotalCount: number = 9999
  @State mGenresItems: Item[] = []

  aboutToAppear(): void {
    this.init()
  }

  async init() {
    this.loadingController?.open()
    const result = await to(this.doGetGenres()).finally(() => {
      this.loadingController?.close()
      this.refreshing = false
    })
    if (!result.error) {
      this.mGenresItems = result.result as Item[]
      this.mTotalCount = this.mGenresItems.length
    }
  }

  // 获取分类
  async doGetGenres() {
    const requestParams: GenresRequest = {}
    requestParams.ParentId = this.mParentId
    requestParams.IncludeItemTypes = 'Movie,Series'
    requestParams.Limit = 100
    const response = await MediaRequest.getGenres(requestParams)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取类型列表失败")
      throw new Error("获取类型列表失败")
    }
    const data = response.data as GenresResponse
    return data.Items
  }


}

export default MediaStoreTypeComponent
