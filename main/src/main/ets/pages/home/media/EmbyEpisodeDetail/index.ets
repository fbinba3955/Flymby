/**
 * 剧集详情信息页面
 */
import { Common } from '../../../../api/Common';
import { curves } from '@kit.ArkUI'
import { MediaRequest } from '../../../../api/emby/MediaRequest';
import ResponseResult from '../../../../api/ResponseResult';
import UiUtils from '../../../../utils/UiUtil';
import { EpisodesRequest } from '../../../../viewmodel/request/EpisodesRequest';
import window from '@ohos.window';
import { ShowsEpisodesRequest } from '../../../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodeDetailResponse, MediaSource, MediaStream } from '../../../../viewmodel/response/EpisodeDetailResponse';
import { EpisodesResponse } from '../../../../viewmodel/response/EpisodesResponse';
import { CommonRequest } from '../../../../api/emby/CommonRequest';
import { PlaybackResponse } from '../../../../viewmodel/media/PlaybackResponse';
import { NextUpRequest } from '../../../../viewmodel/request/NextUpRequest';
import { NextUpResponse } from '../../../../viewmodel/response/NextUpResponse';
import to from '../../../../utils/to';
import { common } from '@kit.AbilityKit';
import { SeasonResponse, SeasonResponseItem } from '../../../../viewmodel/response/SeasonResponse';
import { ImageType } from '../../../../viewmodel/enum/ImageEnum';
import { PlayerParam } from '../../../../viewmodel/navigation-param/PlayerParam';
import ImageView from '../../../../view/ImageView';
import {
  BasicInfoComponent,
  PlayButtonComponent,
  DetailComponent,
  SeasonComponent,
  EpisodesComponent,
  PeopleComponent,
  MediaInfoComponent
} from './components';
import { PreferencesManager } from '@ohos/common/src/main/ets/utils/PreferencesManager';
import { LogUtil } from '@pura/harmony-utils';

@Builder
export function EmbyEpisodeDetailBuilder(name: string, param: Object) {
  EmbyEpisodeDetail({ param: param as Record<string, Object> })
}

@Component
export struct EmbyEpisodeDetail {
  @Consume('navPathStack') navPathStack: NavPathStack;
  private preferencesManager?: PreferencesManager
  private mPlayerIndex: number = 0 // 0：内置播放器 2：WL播放器
  curve = curves.interpolatingSpring(10, 1, 228, 30) //创建一个阶梯曲线
  param: Record<string, Object> = {}
  @State videoType: string = 'Series' // 影片类型 Series: 剧集, Movie: 电影 Episode:单集
  @State itemId: string | undefined = undefined // 当前具体剧集Id
  @State mCurrentIndex: number | undefined = -1 // 当前具体剧集index
  @State itemName: string | undefined = undefined // 当前具体剧集名称
  @State seasonId: string | undefined = undefined // 当前季数Id
  @State seasonName: string | undefined = undefined // 当前季数名称
  @State seriesId: string | undefined = undefined // 当前剧集Id
  @State seriesName: string | undefined = undefined // 当前剧集名称
  @State @Watch("watchEpisodeDetailChange") mEpisodeDetail: EpisodeDetailResponse | undefined = undefined // 当前集数详情
  @State mSeasons: SeasonResponse | undefined = undefined // 当前所有季详信息
  @State mSeasonDetail: EpisodeDetailResponse | undefined = undefined // 当前季详情
  @State mSeriesDetail: EpisodeDetailResponse | undefined = undefined // 当前整个剧集详情
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined // 当前剧集的所有集数
  @State mPlaybackInfo: PlaybackResponse | undefined = undefined // 当前剧集的播放信息
  @State mVideoSources: MediaStream[] = [] // 视频源信息
  @State mVideoSourceIndex: number = 0 // 当前视频源索引
  @State videoDuring: number = 0; // 视频时长 毫秒
  @State playedDuring: number = 0; // 已播放时长
  @State showDetailContent: boolean = false; // 是否显示详情内容
  @State showTitle: boolean = false; // 是否显示标题
  episodeScroller: Scroller = new Scroller()
  @State @Watch('changeCurrentEpisodeIndex') mCurrentEpisodeIndex: number = 0
  @State mCurrentVideoType: string = ''; // video类
  mWindow: window.Window | undefined = undefined
  private scrollToEpisodeMethod?: (episodeIndex: number) => void

  episodeWidth = 240 // Episode组件宽度，定义在这里，涉及到自动滚动

  async init() {
    this.videoType = this.param['videoType'] as string || 'Series'
    if (this.videoType === 'Series') {
      await this.initBySeries()
    }
    else if (this.videoType === 'Episode') {
      await this.initByEpisode()
    }
    else if (this.videoType === 'Movie') {
      await this.initByMovie()
    }
  }

  // 初始化剧集信息
  async initBySeries() {
    this.seasonId = this.param['seasonId'] as string
    this.seriesId = this.param['seriesId'] as string
    if (this.seasonId) { // 通过季信息加载页面

    }
    else if (this.seriesId) { // 通过剧集信息加载页面
      this.seriesName = this.param['seriesName'] as string
      const dialogId: string = UiUtils.showLoadingDialog()
      // 先获取NextUp
      const result = await to(this.doGetNextUp()).finally(() => {
      });
      UiUtils.hideLoadingDialog(dialogId)
      if (result.error != null) {
        return
      }
      const nextUpResponse = result.result as NextUpResponse
      if (nextUpResponse?.Items?.length > 0) {
        this.itemId = nextUpResponse.Items[0].Id
        this.mCurrentIndex = nextUpResponse.Items[0].IndexNumber
        this.initVideoInfoFromItemId()
      } else { // 没有后续播放内容
        // 获取剧集整体信息
        await this.doGetSeriesDetail()
        // 获取所有季信息
        await this.doGetSeasons()
        if (this.mSeasons?.Items && this.mSeasons.Items?.length > 0) {
          const _season = this.mSeasons.Items[0] as SeasonResponseItem
          this.seasonId = _season.Id
          this.seasonName = _season.Name
          // 获取单季下剧集信息
          await this.doGetShowsEpisodes()
          if (this.mEpisodesInfo?.Items && this.mEpisodesInfo?.Items?.length > 0) {
            const _episode = this.mEpisodesInfo.Items[0]
            this.itemId = _episode.Id
            this.mCurrentIndex = _episode.IndexNumber
            this.itemName = _episode.Name
            this.doGetCurrentEpDetail()
            // 获取播放信息
            await this.getPlaybackInfo()
          }
        }
      }
    }
  }

  async initByEpisode() {
    this.itemId = this.param['itemId'] as string
    this.mCurrentIndex = this.param['currentIndex'] as number
    if (this.itemId) { // 通过具体某一集加载页面
      this.itemName = this.param['itemName'] as string
      this.initVideoInfoFromItemId()
    }
  }

  // 初始化电影
  async initByMovie() {
    this.itemId = this.param['movieId'] as string
    this.itemName = this.param['itemName'] as string
    await this.doGetCurrentEpDetail()
    await this.getPlaybackInfo()
  }

  // 从itemId初始化视频信息
  async initVideoInfoFromItemId() {
    // 根据id获取当前集数详情
    await this.doGetCurrentEpDetail()
    // 根据当前itemId，获取当前季详情
    await this.doGetSeasons()
    // 获取剧集整体信息
    await this.doGetSeriesDetail()
    // 获取集数信息
    await this.doGetShowsEpisodes()
    // 获取播放信息
    await this.getPlaybackInfo()
    setTimeout(() => {
      this.scrollToTargetEpisode()
    }, 300);
  }

  // 获取到影片详情后，更新视频源信息
  watchEpisodeDetailChange() {
    this.mVideoSources = this.mEpisodeDetail?.MediaSources.map(source => {
      const _streams = source.MediaStreams
      const _videoStream = _streams.find(stream => stream.Type === 'Video')
      return _videoStream
    }) as MediaStream[]
    this.mVideoSourceIndex = 0
    LogUtil.info(JSON.stringify(this.mVideoSources))
  }

  // 获取集数信息
  async doGetShowsEpisodes() {
    if (!this.seasonId) {
      throw Error('seasonId is null')
    }
    const params: ShowsEpisodesRequest = {
      UserId: Common.getUserId(),
      SeasonId: this.seasonId || '',
      EnableUserData: 'true'
    }
    const response: ResponseResult = await MediaRequest.getShowsEpisodes(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      throw Error('获取剧集集数失败')
    }
    this.mEpisodesInfo = response?.data as EpisodesResponse
    return this.mEpisodesInfo
  }

  // 获取季信息
  async doGetSeasons() {
    if (!this.seriesId) {
      throw Error('seriesId is null')
    }
    const response: ResponseResult = await MediaRequest.getSeasons(this.seriesId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取季信息失败")
      throw Error('获取季信息失败')
    }
    const data = response.data as SeasonResponse
    this.mSeasons = data
    return this.mSeasons
  }

  // 获取当前集数详情
  async doGetCurrentEpDetail() {
    if (!this.itemId) {
      throw Error('itemId is null')
    }
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.itemId || ''
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取当前集数详情失败")
      throw Error('获取当前集数详情失败')
    }
    this.mEpisodeDetail = response?.data as EpisodeDetailResponse
    this.mCurrentEpisodeIndex = this.mEpisodeDetail?.IndexNumber
    this.seasonId = this.mEpisodeDetail?.SeasonId
    this.seasonName = this.mEpisodeDetail?.SeasonName
    this.seriesId = this.mEpisodeDetail?.SeriesId
    this.seriesName = this.mEpisodeDetail?.SeriesName
    return this.mEpisodeDetail
  }

  // 获取整个剧集详情
  async doGetSeriesDetail() {
    if (!this.seriesId) {
      throw Error('seriesId is null')
    }
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.seriesId || ''
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集详情失败")
      throw Error('获取剧集详情失败')
    }
    this.mSeriesDetail = response?.data as EpisodeDetailResponse
    return this.mSeriesDetail
  }

  // 获取播放信息
  async getPlaybackInfo() {
    if (!this.itemId) {
      throw Error('itemId is null')
    }
    const response: ResponseResult = await MediaRequest.postPlaybackInfo(this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      throw Error('获取播放信息失败')
    }
    this.mPlaybackInfo = response.data as PlaybackResponse
  }

  async doGetNextUp() {
    if (!this.seriesId) {
      throw Error('seriesId is null')
    }
    const params: NextUpRequest = {
      SeriesId: this.seriesId || '',
      EnableTotalRecordCount: false,
      Limit: 1,
      EnableUserData: true
    }
    const response: ResponseResult = await MediaRequest.getNextUp(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取NextUp失败")
      throw Error('获取NextUp失败')
    }
    const nextUpResponse = response.data as NextUpResponse
    return nextUpResponse
  }

  // 把当前集数标记为已播放
  async doChangePlayed(played: boolean) {
    const response: ResponseResult = await MediaRequest.changeItemPlayed(played, Common.getUserId(), this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("标记播放状态失败")
      throw Error('标记播放状态失败')
    }
    return response
  }

  // 把当前集数标记为已播放
  async doChangeFavorite(favorite: boolean) {
    const response: ResponseResult =
      await MediaRequest.changeItemFavorite(favorite, Common.getUserId(), this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("标记收藏状态失败")
      throw Error('标记收藏状态失败')
    }
    return response
  }

  // 跟踪当前选中集数变化
  changeCurrentEpisodeIndex() {
    this.scrollToTargetEpisode()
  }

  // 当前剧集是否存在播放进度
  isCurrentEpisodeHasPlayPercent(): boolean {
    return !!(this.mEpisodeDetail?.UserData?.PlayedPercentage && this.mEpisodeDetail?.UserData?.PlayedPercentage > 0)
  }

  // 滚动剧集到指定为止
  // 页面初始化的时候，最好延迟执行以下
  scrollToTargetEpisode() {
    if (this.scrollToEpisodeMethod) {
      this.scrollToEpisodeMethod(this.mCurrentEpisodeIndex)
    }
  }


  // 去播放影片
  gotoPlay(currentIndex: number | undefined) {
    const playerParam = new PlayerParam()
    const coverUrl = CommonRequest.getImageUrl({
      itemId: this.mSeriesDetail?.Id ||this.mEpisodeDetail?.Id ||  '',
      maxWidth: 800,
      imageType: ImageType.主要图片
    })
    playerParam.coverUrl = coverUrl
    playerParam.videoStreamIndex = this.mVideoSourceIndex
    if (currentIndex && currentIndex > 0) { // 有集数，电视剧
      playerParam.videoType = 'list'
      playerParam.items = this.mEpisodesInfo?.Items
      playerParam.currentIndex = currentIndex
      playerParam.playerType = this.mPlayerIndex === 0 ? 'default' : 'wl'
      this.navPathStack?.pushPathByName('EmbyPlayer', playerParam)
    } else { // 电影会进入这里
      playerParam.videoType = this.mEpisodeDetail?.Type || ''
      playerParam.currentIndex = 0
      playerParam.item = this.mEpisodeDetail
      playerParam.playerType = this.mPlayerIndex === 0 ? 'default' : 'wl'
      this.navPathStack?.pushPathByName('EmbyPlayer', playerParam)
    }
  }

  // 头部布局
  @Builder
  headerView() {
    Stack() {
      ImageView({imageUrl: CommonRequest.getImageUrl({
        itemId: this.mEpisodeDetail?.Id || this.mSeriesDetail?.Id ||  '',
        maxWidth: 800,
        imageType: ImageType.主要图片
      }), defaultImageFit: ImageFit.Cover})
        .margin({bottom: "5vp"})
        .height("100%")
        .width("100%")
        .margin({bottom: "5vp"})
      RelativeContainer() {
        Column() {
          Text(this.mEpisodeDetail?.SeriesName || this.mEpisodeDetail?.Name)// 电影使用Name,剧集使用SeriesName
            .fontColor($r('app.color.text_light'))
            .fontSize("20fp")
            .fontWeight(800)
          if (this.mEpisodeDetail?.SeriesName) { // 电影不显示集数
            Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mCurrentEpisodeIndex} - ${this.mEpisodeDetail?.Name}`)
              .fontColor($r('app.color.text_light'))
              .fontSize("12fp")
              .margin({ top: "5vp" })
          }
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

        Row() {
          if (this.mVideoSources && this.mVideoSources.length > 0) {
            Text(this.mVideoSources[this.mVideoSourceIndex]?.DisplayTitle || '媒体信息异常')
              .fontSize(12)
              .fontColor($r('app.color.title_font'))
              .borderRadius("5vp")
              .margin({ right: 0 })
              .width("auto")
              .height("auto")
              .padding({left: 10, right: 10, top: 5, bottom: 5})
              .backgroundColor($r('app.color.background_dark'))
              .borderRadius("10vp")
              .opacity(0.7)
              .bindMenu(this.mVideoSources.length > 1 ? this.VideoStreamMenu : undefined)
          }
        }
        .height("auto")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .margin({ right: "15vp", bottom: '15vp' })
        .alignRules({
          'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
        })

        // 只有PlayedPercentage大于0的时候才显示进度条
        if (this.isCurrentEpisodeHasPlayPercent()) {
          Progress({ value: this.mEpisodeDetail?.UserData?.PlayedPercentage, total: 100, type: ProgressType.Ring })
            .width(25)
            .color($r('app.color.main'))
            .backgroundColor($r('app.color.background_main'))
            .style({ strokeWidth: 5 })
            .margin({ right: "15vp", top: '15vp' })
            .alignRules({
              'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
              'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
            })
        }

        Column() {
          SymbolGlyph($r('sys.symbol.arrow_left'))
            .fontColor([Color.White])
            .fontSize("20fp")
            .margin({left: 20, top: 20})
            .clickEffect({
              scale: 0.5,
              level: ClickEffectLevel.LIGHT
            })
            .onClick(() => {
              this.navPathStack?.pop()
            })
        }
        .width("100%")
        .height(100)
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        })
        .backgroundImage($r('app.media.bg_gradient_trans_up_down'), ImageRepeat.NoRepeat)
        .backgroundImageSize({ width: '100%', height: '100%' })
        .alignItems(HorizontalAlign.Start)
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
  VideoStreamMenu() {
    Menu() {
      ForEach(this.mVideoSources, (source: MediaStream, index) => {
        MenuItem({ content: source.DisplayTitle })
          .onClick(() => {
            this.mVideoSourceIndex = index
          })
      })
    }
  }

  @Builder
  detailContentSheet() {
    Row() {
      Image(CommonRequest.getImageUrl({
        itemId: this.mEpisodeDetail?.SeriesId || this.mEpisodeDetail?.Id || '',
        maxWidth: 200,
        imageType: ImageType.主要图片
      }))
        .width("90vp")
        .height("120vp")
        .alt($r('app.media.ic_no_image_9_16'))
        .objectFit(ImageFit.Cover)
        .margin({ bottom: "5vp", right: "10vp" })
        .borderRadius("5vp")
      Column() {
        Text(this.mEpisodeDetail?.SeriesName || this.mEpisodeDetail?.Name)
          .fontColor($r('app.color.text_main'))
          .fontSize("14fp")
        if (this.mEpisodeDetail?.SeriesName) {
          Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mCurrentEpisodeIndex} - ${this.mEpisodeDetail?.Name}`)
            .fontColor($r('app.color.text_main'))
            .fontSize("12fp")
            .margin({ top: "5vp" })
        } else {
          Text(this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview)
            .fontSize("12fp")
            .lineHeight("16fp")
            .fontColor($r('app.color.text_tip'))
            .margin({ top: "5vp" })
        }
        Text(this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview)
          .fontSize("12fp")
          .lineHeight("16fp")
          .fontColor($r('app.color.text_tip'))
          .margin({ top: "5vp" })
      }
      .flexGrow(1)
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .padding({ bottom: 20 }) // 避开导航条
    }.width("100%")
    .padding("10vp")
    .alignItems(VerticalAlign.Top)
    .justifyContent(FlexAlign.Center)
  }

  sheetOption: SheetOptions = {
    height: SheetSize.FIT_CONTENT,
    width: "100%",
    blurStyle: BlurStyle.Thick,
    showClose: true,
    preferType: SheetType.BOTTOM,
    title: { title: $r('app.string.episode_detail') },
    shouldDismiss: ((sheetDismiss: SheetDismiss) => { // 关闭按钮
      console.log("bind sheet shouldDismiss")
      sheetDismiss.dismiss()
    }),
    onWillDismiss: ((DismissSheetAction: DismissSheetAction) => {
      if (DismissSheetAction.reason == DismissReason.SLIDE_DOWN) {
        DismissSheetAction.dismiss() //注册dismiss行为
      }
    }),
    onWillSpringBackWhenDismiss: ((SpringBackAction: SpringBackAction) => {
      //没有注册springBack, 下拉半模态页面无回弹行为
      // SpringBackAction.springBack()
    }),
  }

  // 信息部分
  @Builder
  infoView() {
    Column() {
      // 评分 + 时间 + 类型 + 工作室
      BasicInfoComponent({
        mSeriesDetail: this.mSeriesDetail,
        mEpisodeDetail: this.mEpisodeDetail
      })

      if (this.mEpisodeDetail) {
        // 播放按钮
        PlayButtonComponent({
          mEpisodeDetail: this.mEpisodeDetail,
          mCurrentIndex: this.mCurrentIndex,
          onPlay: (currentIndex: number | undefined) => {
            this.gotoPlay(currentIndex)
          },
          onChangePlayed: async (played: boolean) => {
            await this.doChangePlayed(played).then(() => {
              this.doGetCurrentEpDetail()
              this.doGetShowsEpisodes()
            })
          },
          onChangeFavorite: async (favorite: boolean) => {
            await this.doChangeFavorite(favorite).then(() => {
              this.doGetCurrentEpDetail()
            })
          }
        })
      }

      // 简介
      DetailComponent({
        mEpisodeDetail: this.mEpisodeDetail,
        mSeriesDetail: this.mSeriesDetail,
        onDetailClick: () => {
          this.showDetailContent = true
        }
      })
      .bindSheet($$this.showDetailContent, this.detailContentSheet(), this.sheetOption)

      // 季
      SeasonComponent({
        mSeasons: this.mSeasons,
        seasonId: this.seasonId,
        onSeasonSelect: async (index: number, text?: string) => {
          this.seasonId = this.mSeasons?.Items && this.mSeasons?.Items[index]?.Id
          // 获取单季下剧集信息
          await this.doGetShowsEpisodes()
          if (this.mEpisodesInfo?.Items && this.mEpisodesInfo?.Items?.length > 0) {
            const _episode = this.mEpisodesInfo.Items[0]
            this.itemId = _episode.Id
            this.mCurrentIndex = _episode.IndexNumber
            this.itemName = _episode.Name
            this.doGetCurrentEpDetail()
            // 获取播放信息
            await this.getPlaybackInfo()
          }
        }
      })

      // 剧集列表
      EpisodesComponent({
        mEpisodesInfo: this.mEpisodesInfo,
        mCurrentEpisodeIndex: this.mCurrentEpisodeIndex,
        episodeWidth: this.episodeWidth,
        onEpisodeClick: (itemId: string, indexNumber: number) => {
          this.itemId = itemId
          this.mCurrentIndex = indexNumber
          this.doGetCurrentEpDetail()
        },
        onScrollerReady: (scroller: Scroller, scrollToEpisode: (episodeIndex: number) => void) => {
          this.episodeScroller = scroller
          this.scrollToEpisodeMethod = scrollToEpisode
        }
      })

      // 导演 + 演员
      PeopleComponent({
        mSeriesDetail: this.mSeriesDetail,
        mEpisodeDetail: this.mEpisodeDetail,
        onPersonClick: (personId: string) => {
          const params: Record<string, Object> = {
            "personId": personId,
          }
          this.navPathStack?.pushPathByName('PersonDetailPage', params)
        }
      })

      // 媒体信息
      MediaInfoComponent({
        mEpisodeDetail: this.mEpisodeDetail,
        mediaStreamIndex: this.mVideoSourceIndex
      })
    }.width("100%")
    .padding("10vp")
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  ToolbarTitle() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.End }) {
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize("20fp")
          .fontColor([$r("app.color.text_main")])
          .margin({ right: "20vp" })
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.mEpisodeDetail?.SeriesName || this.mEpisodeDetail?.Name)
            .fontSize("16vp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800)

          if (this.mEpisodeDetail?.SeriesName) {
            Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mCurrentEpisodeIndex} - ${this.mEpisodeDetail?.Name}`)
              .margin({ top: "2vp" })
              .fontSize("12vp")
              .fontColor($r('app.color.text_tip'))
          }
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
    .height(65)
    .backgroundColor($r('app.color.background_main'))

  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.TopStart }) {
        Scroll() {
          Column() {
            this.headerView()
            this.infoView()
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
      let context = getContext(this) as common.UIAbilityContext
      this.mWindow = context.windowStage.getMainWindowSync()
      this.preferencesManager = new PreferencesManager(getContext())
      if (this.preferencesManager?.has("playerIndex")) {
        this.mPlayerIndex = this.preferencesManager?.get("playerIndex", 0) as number
      }
    })
    .onAppear(() => {

    })
    .onHidden(() => {
    })
    .onShown(() => {
      this.mWindow?.setWindowLayoutFullScreen(false)
      this.mWindow?.setPreferredOrientation(window.Orientation.UNSPECIFIED)
      this.mWindow?.setSpecificSystemBarEnabled("navigationIndicator", true)
      this.mWindow?.setSpecificSystemBarEnabled("status", false)
      this.init()
    })
    .onDisAppear(() => {
    })
  }
}
