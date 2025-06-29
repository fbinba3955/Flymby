import { LogUtil } from '@pura/harmony-utils'
import { CommonRequest } from '../../../api/emby/CommonRequest'
import { MediaRequest } from '../../../api/emby/MediaRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import DeviceUtil from '../../../utils/DeviceUtil'
import to from '../../../utils/to'
import UiUtils from '../../../utils/UiUtil'
import LoadingDialogView from '../../../view/Dialog/LoadingDialogView'
import ImageView from '../../../view/ImageView'
import SmallCircleText from '../../../view/SmallCircleText'
import { ImageType } from '../../../viewmodel/enum/ImageEnum'
import { Item, ItemsResponse } from '../../../viewmodel/response/ItemsResponse'
import { PersonDetailResponse } from '../../../viewmodel/response/PersonDetailResponse'

@Builder
export function PersonDetailPageBuilder(name: string, param: Object) {
  PersonDetailPage({ param: param as Record<string, Object> })
}


@Component
struct PersonDetailPage {
  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        Scroll() {
          Column() {
            this.headerView()
            Column() {
              Text(this.mPersonDetail?.Overview)
                .fontSize(12)
                .fontColor($r('app.color.text_tip'))
                .margin({bottom: 10})
              if (this.mSeries?.Items && this.mSeries.Items.length > 0) {
                this.SeriesView()
              }
              if (this.mMovies?.Items && this.mMovies.Items.length > 0) {
                this.MovieView()
              }
              if (this.mEpisodes?.Items && this.mEpisodes.Items.length > 0) {
                this.EpisodeView()
              }
            }.padding(10)
          }.width("100%")
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Start)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
        .width("100%")
        .height("100%")
        // 设置底部绘制延伸到导航条
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .alignSelf(ItemAlign.Start)
        .padding({ bottom: '10vp' })

        if (this.showTitle) {
          this.ToolbarTitle()
        }
      }
      .width("100%")
      .height("100%")
    }
    .hideTitleBar(true)
    .onWillAppear(() => {
      this.mPersonId = this.param['personId'] as string
    })
    .onAppear(() => {
      this.init()
    })
    .onShown(() => {

    })
    .onDisAppear(() => {

    })
  }

  // 头部布局
  @Builder
  headerView() {
    Stack() {
      ImageView({imageUrl: CommonRequest.getImageUrl({
        itemId: this.mPersonId || '',
        maxWidth: 800,
        imageType: ImageType.主要图片
      }), defaultImageFit: ImageFit.Cover})
        .margin({bottom: "5vp"})
        .height("100%")
        .width("100%")
        .margin({bottom: "5vp"})
      RelativeContainer() {
        Column() {
          Text(this.mPersonDetail?.Name)
            .fontColor($r('app.color.text_light'))
            .fontSize("20fp")
            .fontWeight(800)
        }
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.End)
        .alignRules({
          'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        })
        .width("100%")
        .height("50%")
        .padding("15vp")
        .backgroundImage($r('app.media.bg_gradient_trans_down_up'), ImageRepeat.NoRepeat)
        .backgroundImageSize({ width: '100%', height: '100%' })

        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontColor([$r('app.color.text_light')])
          .fontSize("20fp")
          .alignRules({
            'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
            'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          })
          .margin({ left: "20vp", top: "30vp" })
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
      }
      .height("100%")
      .width("100%")
    }
    .width("100%")
    .height("250vp")
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const position = newValue.globalPosition
      LogUtil.info("position", position.y + "")
      if (position?.y && position.y < -250) {
        this.showTitle = true
      } else {
        this.showTitle = false
      }
    })
  }

  @Builder
  ToolbarTitle() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.End }) {
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize("20fp")
          .margin({ right: "20vp" })
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.mPersonDetail?.Name)
            .fontSize("16vp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800)
            .margin({ bottom: "2vp" })
        }.alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.End)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .padding({
        top: "10vp",
        bottom: "10vp",
        left: "20vp",
        right: "20vp"
      })

      Flex()
        .width("100%")
        .height("1px")
        .backgroundColor($r('app.color.text_tip'))
    }
    .width("100%")
    .height(DeviceUtil.cutoutAreaHeightFromTop + 65)
    .backgroundColor($r('app.color.background_main'))

  }

  @Builder
  ItemView(item: Item) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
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
        if (item?.UserData?.UnplayedItemCount && item?.UserData?.UnplayedItemCount > 0) {
          SmallCircleText({ text: item.UserData?.UnplayedItemCount + "" })
        }
      }

      Text(item.Name && item.Name?.length > 6 ? item.Name.substring(0, 6) + '…' : item.Name)
        .fontSize("10fp")
        .fontColor($r('app.color.text_main'))
        .width("90pv")
        .maxLines(1)
    }
    .alignItems(HorizontalAlign.Start)
    .clickEffect(CommonStyles.itemClickEffect)
    .margin({right: 5})
    .onClick(() => {
      const params: Record<string, Object> = {
        "itemId": item.Id + "",
        "movieId": item.Id + "",
        "seriesId": item.Id + "",
        "videoType": item.Type + "",
      }
      this.navPathStack?.pushPathByName('EmbyEpisodeDetail', params)
    })
  }

  @Builder
  EpisodeItem(item: Item) {
    Column() {
      Stack() {
        Image(CommonRequest.getImageUrl({
          itemId: item.Id || '',
          maxWidth: 200,
          imageType: ImageType.主要图片
        }))
          .alt($r('app.media.ic_no_image_16_9'))
          .width("100%")
          .height("100%")
          .objectFit(ImageFit.Cover)
          .borderColor($r('app.color.main'))
          .borderRadius("5vp");
      }
      .width("160vp")
      .height("90vp")
      .borderRadius("5vp")
      .margin({ bottom: "5vp" })
      .clickEffect(CommonStyles.itemClickEffect)
      .onClick(() => {

      })

      Text(item.SeriesName)
        .fontColor($r('app.color.text_main'))
        .fontSize("10vp")
        .padding({ left: '2vp' })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(160)
        .margin({bottom: 2})

      Text(`${item.IndexNumber || '-'}.${item.Name}`)
        .fontColor($r('app.color.text_tip'))
        .fontSize("10vp")
        .padding({ left: '2vp' })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(160)
    }
    .margin({ right: 10 })
    .alignItems(HorizontalAlign.Start);
  }

  @Builder
  SeriesView() {
    Column() {
      Row() {
        Text($r('app.string.series'))
          .fontSize("16fp")
          .fontColor($r('app.color.text_main'))
          .fontWeight(800)
          .margin({ bottom: 5 })
      }.width("100%")

      Scroll() {
        Row() {
          ForEach(this.mSeries?.Items || [], (item: Item) => {
            this.ItemView(item)
          })
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .alignSelf(ItemAlign.Start)
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }.margin({bottom: 10})
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  MovieView() {
    Column() {
      Row() {
        Text($r('app.string.movie'))
          .fontSize("16fp")
          .fontColor($r('app.color.text_main'))
          .fontWeight(800)
          .margin({ bottom: 5 })
      }.width("100%")

      Scroll() {
        Row() {
          ForEach(this.mMovies?.Items || [], (item: Item) => {
            this.ItemView(item)
          })
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .alignSelf(ItemAlign.Start)
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }.margin({bottom: 10})
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EpisodeView() {
    Column() {
      Row() {
        Text($r('app.string.episode'))
          .fontSize("16fp")
          .fontColor($r('app.color.text_main'))
          .fontWeight(800)
          .margin({ bottom: 5 })
      }.width("100%")

      Scroll() {
        Row() {
          ForEach(this.mEpisodes?.Items || [], (item: Item) => {
            this.EpisodeItem(item)
          })
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .alignSelf(ItemAlign.Start)
      }.scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }.margin({bottom: 10})
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Center)
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })
  @State showTitle: boolean = false; // 是否显示标题
  param: Record<string, Object> = {}
  mPersonId: string | undefined = undefined
  @State mPersonDetail: PersonDetailResponse | undefined = undefined
  @State mSeries: ItemsResponse | undefined = undefined
  @State mMovies: ItemsResponse | undefined = undefined
  @State mEpisodes: ItemsResponse | undefined = undefined

  async init() {
    // 获取演员详情
    await this.getPersonDetail()
    await this.getPersonMedia('Series') // 剧集
    await this.getPersonMedia('Movie') // 电影
    await this.getPersonMedia('Episode') // 单集
  }

  async getPersonDetail() {
    // 获取演员详情
    this.loadingController.open()
    const result = await to(MediaRequest.getOneUserItem(this.mPersonId + '')).finally(() => {
      this.loadingController?.close()
    })
    if (result.error) {
      UiUtils.toast('获取演员信息失败')
      throw new Error('获取演员信息失败')
    }
    this.mPersonDetail = result.result as PersonDetailResponse
    return this.mPersonDetail
  }

  // 获取演员相关剧集
  async getPersonMedia(mediaType: string = 'Series') {
    // 获取演员相关剧集
    this.loadingController.open()
    const params: Record<string, string> = {}
    params['PersonIds'] = this.mPersonId + ''
    params['ImageTypeLimit'] = '1'
    params['StartIndex'] = '0'
    params['SortBy'] = 'DateLastContentAdded,SortName'
    params['SortOrder'] = 'Ascending'
    params['IncludeItemTypes'] = mediaType
    params['Recursive'] = 'true'
    params['Limit'] = '30'
    params['CollapseBoxSetItems'] = 'false'
    params['Fields'] =
      'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,CriticRating,OfficialRating'
    params['EnableUserData'] = 'true'
    params['EnableTotalRecordCount'] = 'true'
    const result = await to(MediaRequest.getItemsByOption(params)).finally(() => {
      this.loadingController?.close()
    })
    if (result.error) {
      UiUtils.toast('获取演员相关剧集失败')
      throw new Error('获取演员相关剧集失败')
    }
    if (mediaType === "Movie") {
      this.mMovies = result.result as ItemsResponse
      return this.mMovies
    } else if (mediaType === "Series") {
      this.mSeries = result.result as ItemsResponse
      return this.mSeries
    } else if (mediaType === "Episode") {
      this.mEpisodes = result.result as ItemsResponse
      return this.mEpisodes
    } else {
      return null
    }
  }
}
