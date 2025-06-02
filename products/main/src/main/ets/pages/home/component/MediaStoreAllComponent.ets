import { CommonRequest } from '../../../api/emby/CommonRequest'
import { MediaRequest } from '../../../api/emby/MediaRequest'
import ResponseResult from '../../../api/ResponseResult'
import Constants from '../../../constants/Constants'
import { CommonStyles } from '../../../styles/CommonStyles'
import { PreferencesManager } from '../../../utils/PreferencesManager'
import StringUtil from '../../../utils/StringUtil'
import to from '../../../utils/to'
import UiUtils from '../../../utils/UiUtil'
import SmallCircleText from '../../../view/SmallCircleText'
import { ImageType } from '../../../viewmodel/enum/ImageEnum'
import { SortType } from '../../../viewmodel/enum/SortType'
import { Item, ItemsResponse } from '../../../viewmodel/response/ItemsResponse'

interface menuItem {
  value: string,
  key?: SortType,
}

/**
 * 媒体库所有视图
 */
@Component
struct MediaStoreAllComponent {
  build() {
    Column() {
      Row() {
        Text('共 ' + this.mTotalCount + '项')
          .fontSize(12)
          .fontColor($r('app.color.text_tip'))
        Row() {
          Select(this.orders)
            .selected(this.mSortOrderIndex)
            .value(this.orders[this.mSortOrderIndex].value)
            .SelectStyle()
            .onSelect((index: number, text?: string | undefined) => {
              this.mSortOrderIndex = index;
              this.mSortOrder = this.orders[index].key || SortType.DateLastContentAdded;
              // 持久化存储
              this.preferencesManager?.put(Constants.EMBY_SORT_ORDER, this.mSortOrder)
              this.preferencesManager?.flush()
              this.init();
            })
            .margin({ left: 5 })
          Select(this.sorts)
            .selected(this.mSortByIndex)
            .value(this.sorts[this.mSortByIndex].value)
            .SelectStyle()
            .onSelect((index: number, text?: string | undefined) => {
              this.mSortByIndex = index;
              this.mSortBy = this.sorts[index].key || SortType.DateLastContentAdded
              // 持久化存储
              this.preferencesManager?.put(Constants.EMBY_SORT_TYPE, this.mSortBy)
              this.preferencesManager?.flush()
              this.init()
            })
            .margin({left: 5})
        }
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
      .height(40)
      .padding({ left: 5, right: 5 })

      Refresh({ refreshing: $$this.refreshing }) {
        Grid(this.scroller) {
          ForEach(this.mItems, (item: Item, index) => {
            GridItem() {
              this.ItemView(item)
            }
          })
        }
        // .columnsTemplate('1fr 1fr 1fr')
        // .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr')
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
        .onScrollStop(() => {
          if (this.scroller?.isAtEnd()) {
            this.loadNextPage()
          }
        })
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
        if (item?.UserData?.UnplayedItemCount && item?.UserData?.UnplayedItemCount > 0) {
          SmallCircleText({ text: item.UserData?.UnplayedItemCount + "" })
        }
      }

      Text(item.Name && item.Name?.length > 6 ? item.Name.substring(0, 6) + '…' : item.Name)
        .fontSize(12)
        .margin({left: 3, right: 3})
        .fontColor($r('app.color.text_main'))
        .width("100%")
        .maxLines(2)
    }
    .alignItems(HorizontalAlign.Start)
    .clickEffect(CommonStyles.itemClickEffect)
    .width(110)
    .onClick(() => {
      const params: Record<string, Object> = {
        "movieId": item.Id + "",
        "seriesId": item.Id + "",
        "videoType": item.Type + "",
      }
      this.navPathStack?.pushPathByName('EmbyEpisodeDetail', params)
    })
  }

  sorts: menuItem[] = [
    { value: '名称', key: SortType.SortName },
    { value: '最后一集日期', key: SortType.DateLastContentAdded },
    { value: '创建日期', key: SortType.DateCreated },
    { value: '评分', key: SortType.CommunityRating },
    { value: '随机', key: SortType.Random },
    { value: '播放日期', key: SortType.SeriesDatePlayed },
    { value: '出品年份', key: SortType.ProductionYear },
    { value: '首映日期', key: SortType.PremiereDate },
    { value: '官方分级', key: SortType.OfficialRating },
    { value: '影评人评分', key: SortType.CriticRating }];
  orders: menuItem[] = [{ value: '降序', key: SortType.降序 },
    { value: '升序', key: SortType.升序 }];
  pageCountLimit = 60
  private preferencesManager?: PreferencesManager
  @Consume('navPathStack') navPathStack: NavPathStack;
  param: Record<string, Object> = {}
  @State refreshing: boolean = false
  @State mPageEnd: boolean = false // 到底了
  @State mItemStartIndex: number = 0
  @State mTotalCount: number = 9999
  @Prop mParentId: string = ''
  @State mItems: Item[] | undefined = undefined
  @State mSortByIndex: number = 0
  @State mSortBy: SortType = SortType.SortName // 初始的排序类型
  @State mSortOrderIndex: number = 0
  @State mSortOrder: SortType = SortType.升序
  @Prop genresIds: string = ''
  loadingController: CustomDialogController | undefined = undefined
  scroller: Scroller = new Scroller()

  aboutToAppear(): void {
    this.preferencesManager = new PreferencesManager(getContext())
    this.init()
  }

  async init(isNext = false) {
    // 获取保存好的排序类型与升降序
    this.mSortBy = this.preferencesManager?.get(Constants.EMBY_SORT_TYPE, SortType.SortName) as SortType
    this.mSortByIndex = this.sorts.findIndex((item) => item.key === this.mSortBy)
    this.mSortOrder = this.preferencesManager?.get(Constants.EMBY_SORT_ORDER, SortType.升序) as SortType
    this.mSortOrderIndex = this.orders.findIndex((item) => item.key === this.mSortOrder)
    if (!isNext) {
      this.mTotalCount = 9999
      this.mItemStartIndex = 0
      this.mPageEnd = false
    }
    const result = await to(this.doGetItems()).finally(() => {
    })
    if (!result.error) {
      if (isNext) {
        this.mItems = this.mItems?.concat(result.result as Item[])
      } else {
        this.mItems = result.result as Item[]
      }
    }
    this.refreshing = false
    if (this.mItems && this.mItems?.length >= this.mTotalCount) {
      this.mPageEnd = true
    }
  }

  async doGetItems() {
    this.loadingController?.open()
    const requestParams: Record<string, string> = {}
    requestParams['SortBy'] = this.mSortBy?.toString()
    requestParams['SortOrder'] = this.mSortOrder?.toString()
    requestParams['ParentId'] = this.mParentId || ''
    requestParams['Limit'] = this.pageCountLimit + ""
    requestParams['Recursive'] = true + ""
    requestParams['Fields'] =
      'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,OfficialRating'
    requestParams['StartIndex'] = this.mItemStartIndex + ""
    requestParams['EnableImageTypes'] = 'Primary,Backdrop,Thumb,Banner'
    requestParams['ImageTypeLimit'] = "1"
    requestParams['IncludeItemTypes'] = 'Movie,Series'
    requestParams['EnableUserData'] = true + ""
    requestParams['EnableImages'] = "true"
    if (!StringUtil.isNullStr(this.genresIds)) {
      requestParams['GenreIds'] = this.genresIds
    }
    const response: ResponseResult = await MediaRequest.getItemsByOption(requestParams)
    this.loadingController?.close()
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      throw new Error("获取剧集集数失败")
    }
    const data: ItemsResponse = response.data as ItemsResponse
    this.mTotalCount = data?.TotalRecordCount || 0
    return data?.Items
  }

  // 加载下一页
  async loadNextPage() {
    if (this.mPageEnd) {
      return
    }
    if (this.mItemStartIndex + this.pageCountLimit < this.mTotalCount) {
      this.mItemStartIndex = this.mItemStartIndex + this.pageCountLimit
      await this.init(true)
    } else {
      this.mPageEnd = true
      UiUtils.toast("没有更多影片了")
    }
  }
}

export default MediaStoreAllComponent

@Extend(Select)
function SelectStyle() {
  .controlSize(ControlSize.SMALL)
  .font({ size: 12, weight: 500 })
  .fontColor($r('app.color.text_main'))
  .selectedOptionFont({ size: 12, weight: 200 })
  .optionFont({ size: 12, weight: 200 })
  .space(2)
  .arrowPosition(ArrowPosition.END)
  .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
  .optionWidth(150)
}
