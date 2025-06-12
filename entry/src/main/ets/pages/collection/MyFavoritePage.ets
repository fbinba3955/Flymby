import { CommonRequest } from '../../api/emby/CommonRequest';
import { MediaRequest } from '../../api/emby/MediaRequest';
import ResponseResult from '../../api/ResponseResult';
import { CommonStyles } from '../../styles/CommonStyles';
import to from '../../utils/to';
import UiUtils from '../../utils/UiUtil';
import NoContentView from '../../view/NoContentView';
import { ImageType } from '../../viewmodel/enum/ImageEnum';
import { Item, ItemsResponse } from '../../viewmodel/response/ItemsResponse';

/**
 * 我的收藏页面
 */
@Entry
@Component
struct MyFavoritePage {
  // 构建视图
  build() {
    NavDestination() {
      Column() {

        Refresh({ refreshing: $$this.refreshing, offset: 120, friction: 100 }) {
          Scroll() {
            if (this.empty) {
              Column() {
                NoContentView({
                  content: $r('app.string.no_collection'),
                })
              }
              .width("100%")
              .height("100%")
            } else {
              // 内容
              Column() {
                // 收藏的内容展示
                if (this.mSeriesItems && this.mSeriesItems.length > 0) {
                  this.ZoneView("Series")
                }
                if (this.mMovieItems && this.mMovieItems.length > 0) {
                  this.ZoneView("Movie")
                }
                if (this.mEpisodeItems && this.mEpisodeItems.length > 0) {
                  this.ZoneView("Episode")
                }
              }
              .width("100%")
              .padding(10)
              .alignItems(HorizontalAlign.Start)
              .justifyContent(FlexAlign.Start)
            }
          }
          .width("100%")
          .scrollBar(BarState.Off)
          .padding({ bottom: 200 })
        }
        .onStateChange((refreshStatus: RefreshStatus) => {
          console.info('Refresh onStatueChange state is ' + refreshStatus)
        })
        .onOffsetChange((value: number) => {
          console.info('Refresh onOffsetChange offset:' + value)
        })
        .onRefreshing(() => {
          this.init()
        })
        .refreshOffset(64)
        .pullToRefresh(true)
      }
      .height('100%')
      .width('100%')
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
    .title(this.title)
    .onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack
    })
  }

  // 区域View
  @Builder
  ZoneView(videoType: string) {
    if (videoType === 'Movie' || videoType === 'Series') {
      Column() {
        Text(videoType === "Movie" ? $r('app.string.favorite_movie') : $r('app.string.favorite_series'))
          .margin({ bottom: "5vp" })
          .fontSize("16fp")
          .fontWeight(800)
          .fontColor($r('app.color.text_main'))
        Scroll() {
          Row() {
            ForEach(videoType === "Movie" ? this.mMovieItems : this.mSeriesItems, (item: Item, index) => {
              this.itemView(item)
            })
          }
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.Start)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
      .width("100%")
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: 20 })
    } else if (videoType === 'Episode') {
      Column() {
        Text($r('app.string.favorite_episode'))
          .margin({ bottom: "5vp" })
          .fontSize("16fp")
          .fontWeight(800)
          .fontColor($r('app.color.text_main'))
        Scroll() {
          Row() {
            ForEach(this.mEpisodeItems, (item: Item, index) => {
              this.itemViewHorizontal(item)
            })
          }
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.Start)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }
      .width("100%")
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: 20 })
    } else {
      Column() {
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ bottom: 20 })
    }
  }

  // 图片 + 文字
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
    .margin({ right: 10 })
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

  // 横向图片 + 文字
  @Builder
  itemViewHorizontal(item: Item) {
    Column() {
      Image(CommonRequest.getImageUrlById(CommonRequest.createImageUrlParams(item.Id + "", 600,
        ImageType.主要图片)))// 直接加载网络地址，请填写一个具体的网络图片地址
        .alt($r('app.media.ic_no_image_9_16'))// 使用alt，在网络图片加载成功前使用占位图
        .height(90)
        .width(160)
        .objectFit(ImageFit.Cover)
        .autoResize(true)
        .backgroundColor($r('app.color.bg_placeholder'))
        .borderRadius("5vp")
        .margin({ bottom: "5vp" })
      Text(item.SeriesName)
        .fontSize(10)
        .fontColor($r('app.color.text_main'))
        .maxLines(1)
        .margin({ bottom: "2vp" })
      Text(item.SeasonName + ' - ' + item.Name)
        .fontSize(10)
        .fontColor($r('app.color.text_tip'))
        .maxLines(1)
        .margin({ bottom: "2vp" })
    }
    .alignItems(HorizontalAlign.Center)
    .margin({ right: 10 })
    .clickEffect(CommonStyles.itemClickEffect)
    .onClick(() => {
      const params: Record<string, Object> = {
        "itemId": item.Id + "",
        "videoType": item.Type + "",
      }
      this.navPathStack?.pushPathByName('EmbyEpisodeDetail', params)
    })
  }

  // 标题
  @State title: Resource | string = $r('app.string.collection')
  @State refreshing: boolean = false
  navPathStack: NavPathStack | undefined = undefined
  loadingController: CustomDialogController | undefined = undefined
  @State empty: boolean = false
  // 数据，用于View的数据绑定，刷新View显示内容
  @State @Watch('itemChange') mSeriesItems: Item[] = [] // 电视剧整体收藏数据
  @State @Watch('itemChange') mMovieItems: Item[] = [] // 电影收藏数据
  @State @Watch('itemChange') mEpisodeItems: Item[] = [] // 单集收藏数据

  aboutToAppear(): void {
    this.init()
  }

  async init() {
    const result1 = await to(this.doGetItems("Series").finally(() => {
    }));
    if (result1.error) {
      return
    }
    this.mSeriesItems = result1.result || []
    const result2 = await to(this.doGetItems("Movie").finally(() => {
    }));
    if (result2.error) {
      return
    }
    this.mMovieItems = result2.result || []
    const result3 = await to(this.doGetItems("Episode").finally(() => {
    }));
    if (result3.error) {
      return
    }
    this.mEpisodeItems = result3.result || []
    this.refreshing = false
  }

  itemChange() {
    this.empty = this.mSeriesItems.length === 0 && this.mMovieItems.length === 0 && this.mEpisodeItems.length === 0
  }

  // 请求某一类型收藏数据
  async doGetItems(favoriteType: string): Promise<Item[]> {
    this.loadingController?.open()
    const requestParams: Record<string, string> = this.createParamByType(favoriteType)
    const response: ResponseResult = await MediaRequest.getItemsByOption(requestParams)
    this.loadingController?.close()
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      throw new Error("获取剧集集数失败")
    }
    const data: ItemsResponse = response.data as ItemsResponse
    return data?.Items || []
  }

  // 构建通用查询参数
  createCommonParam() {
    const requestParams: Record<string, string> = {}
    requestParams['SortBy'] = "SortName"
    requestParams['SortOrder'] = "Ascending"
    requestParams['ParentId'] = ''
    requestParams['Filters'] = 'IsFavorite' // 筛选出喜欢的
    requestParams['Limit'] = 30 + ""
    requestParams['Recursive'] = true + ""
    requestParams['Fields'] =
      'BasicSyncInfo,Container,PrimaryImageAspectRatio,ProductionYear,Status,EndDate,CommunityRating,OfficialRating'
    requestParams['StartIndex'] = "0"
    requestParams['EnableImageTypes'] = 'Primary,Backdrop,Thumb,Banner'
    requestParams['ImageTypeLimit'] = "1"
    requestParams['EnableUserData'] = true + ""
    requestParams['EnableImages'] = "true"
    return requestParams
  }

  // 构建不同类型的查询参数
  createParamByType(favoriteType: string) {
    const requestParams = this.createCommonParam()
    requestParams['IncludeItemTypes'] = favoriteType // 这个属性用来查找不同类型的数据
    return requestParams
  }
}

@Builder
export function MyFavoritePageBuilder(name: string, param: Object) {
  MyFavoritePage()
}
