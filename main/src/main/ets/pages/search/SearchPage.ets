import { common } from '@kit.AbilityKit';
import UiUtils from '../../utils/UiUtil';
import { window } from '@kit.ArkUI';
import InputGroup from '../../view/InputGroup';
import LoadingDialogView from '../../view/Dialog/LoadingDialogView';
import { Item, ItemsResponse } from '../../viewmodel/response/ItemsResponse';
import ResponseResult from '../../api/ResponseResult';
import { MediaRequest } from '../../api/emby/MediaRequest';
import to from '../../utils/to';
import { CommonRequest } from '../../api/emby/CommonRequest';
import { ImageType } from '../../viewmodel/enum/ImageEnum';
import { CommonStyles } from '../../styles/CommonStyles';

@Builder
export function SearchPageBuilder() {
  SearchPage()
}

@Component
export struct SearchPage {
  @State message: string = 'Hello World';

  build() {
    NavDestination() {
      RelativeContainer() {

        Column() {
          TextInput({ text: this.searchKeyword, placeholder: '搜索关键字' })
            .placeholderColor(Color.Grey)
            .placeholderFont({ size: 14, weight: 400 })
            .caretColor(Color.Blue)
            .fontColor($r('app.color.text_main'))
            .height(40)
            .fontSize(14)
            .onChange(value => {
              this.searchKeyword = value
            })
            .onSubmit(async (enterKey: EnterKeyType, event: SubmitEvent) => {
              // 调用keepEditableState方法，输入框保持编辑态
              // event.keepEditableState()
              if (!this.searchKeyword || this.searchKeyword.length <= 0) {
                return;
              }
              let searchTerm = this.searchKeyword
              if (this.searchKeyword?.length === 1) {
                searchTerm += '%'
              }
              const result = await to(this.doGetSearch(searchTerm)).finally(() => {})
              if (!result.error) {
                this.searchResultItems = result.result as Item[]
              }
            })
          Grid(this.scroller) {
            ForEach(this.searchResultItems, (item: Item, index) => {
              GridItem() {
                this.itemView(item)
              }
            })
          }
          .columnsGap(5)
          .rowsGap(5)
          .columnsTemplate('repeat(auto-fit, 90)')
          .width('100%')
          .backgroundColor($r('app.color.background_main'))
          .padding({
            top: 0,
            bottom: 50,
            right: 0,
            left: 0
          })
          .margin({top: 10})
          .scrollBar(BarState.Off)
          .onScrollStop(() => {

          })
          // Scroll() {
          //   Row() {
          //     ForEach(this.searchResultItems, (item: Item, index) => {
          //       this.itemView(item)
          //     })
          //   }
          //   .width("100%")
          //   .margin({top: 10})
          // }
          // .scrollable(ScrollDirection.Vertical)
          // .scrollBar(BarState.Off)
          // .align(Alignment.Top)
          // .width("100%")
          // .height("100%")
          // // 设置底部绘制延伸到导航条
          // .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          // .alignSelf(ItemAlign.Start)
          // .padding({ bottom: '10vp' })
        }
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        })
      }
      .height('100%')
      .width('100%')
    }
    .title(getContext().resourceManager.getStringSync($r('app.string.search')))
    .onWillAppear(() => {
      let context = getContext(this) as common.UIAbilityContext
      this.mWindow = context.windowStage.getMainWindowSync()
    })
    .onAppear(() => {

    })
    .onHidden(() => {
    })
    .onShown(() => {
      // this.mWindow?.setWindowLayoutFullScreen(false)
      // this.mWindow?.setPreferredOrientation(window.Orientation.UNSPECIFIED)
      // this.mWindow?.setSpecificSystemBarEnabled("navigationIndicator", true)
      // this.mWindow?.setSpecificSystemBarEnabled("status", false)
      UiUtils.setWindowNormal(this.mWindow)
      // this.init()
    })
    .onDisAppear(() => {
    })
  }

  // 横向图片
  @Builder
  itemView(item: Item) {
    Column() {
      Image(CommonRequest.getImageUrlById(CommonRequest.createImageUrlParams(item.Id + "", 200,
        ImageType.主要图片)))// 直接加载网络地址，请填写一个具体的网络图片地址
        .alt($r('app.media.ic_no_image_9_16'))// 使用alt，在网络图片加载成功前使用占位图
        .height("130vp")
        .width("90vp")
        .objectFit(ImageFit.Cover)
        .autoResize(true)
        .backgroundColor($r('app.color.bg_placeholder'))
        .borderRadius("5vp")
        .margin({ bottom: "5vp" })
      Text(item.Name && item.Name.length > 6 ? item.Name.substring(0, 6) + '…' : item.Name)
        .fontSize("10fp")
        .fontColor($r('app.color.text_main'))
        .width("90pv")
        .maxLines(1)
    }
    .clickEffect(CommonStyles.itemClickEffect)
    .onClick(() => {
      const params: Record<string, Object> = {
        "movieId": item.Id + "",
        "seriesId": item.Id + "",
        "videoType": item.Type + "",
      }
      this.navPathStack?.pushPathByName('EmbyEpisodeDetail', params)
    })
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  mWindow: window.Window | undefined = undefined
  @State searchKeyword: string | undefined = undefined
  @State mTotalCount: number = 0
  @State searchResultItems: Item[] | undefined = undefined

  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  scroller: Scroller = new Scroller()

  async doGetSearch(searchKey: string) {
    this.loadingController.open()
    const requestParams: Record<string, string> = {}
    requestParams['SortBy'] = 'SortName'
    requestParams['SortOrder'] = 'Ascending'
    requestParams['Limit'] = 50 + ""
    requestParams['Recursive'] = true + ""
    requestParams['Fields'] =
      'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,Status,EndDate,Path,CommunityRating,OfficialRating'
    requestParams['StartIndex'] = "0"
    requestParams['EnableImageTypes'] = 'Primary,Backdrop,Thumb'
    requestParams['ImageTypeLimit'] = "1"
    requestParams['IncludeItemTypes'] = 'Movie,Series,BoxSet'
    requestParams['EnableUserData'] = true + ""
    requestParams['EnableImages'] = "true"
    requestParams['SearchTerm'] = searchKey
    const response: ResponseResult = await MediaRequest.getItemsByOption(requestParams)
    this.loadingController?.close()
    if (response.errorCode !== 0) {
      UiUtils.toast("搜索失败")
      throw new Error("搜索失败")
    }
    const data: ItemsResponse = response.data as ItemsResponse
    this.mTotalCount = data?.TotalRecordCount || 0
    return data?.Items
  }
}