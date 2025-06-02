/**
 * 剧集详情信息页面
 */
import { Common } from '../../../../api/Common';
import { curves } from '@kit.ArkUI'
import { MediaRequest } from '../../../../api/emby/MediaRequest';
import ResponseResult from '../../../../api/ResponseResult';
import UiUtils from '../../../../utils/UiUtil';
import { Item } from '../../../../viewmodel/home/ResumesResponse';
import { EpisodesRequest } from '../../../../viewmodel/request/EpisodesRequest';
import window from '@ohos.window';
import { ShowsEpisodesRequest } from '../../../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodeDetailResponse, Person } from '../../../../viewmodel/response/EpisodeDetailResponse';
import { EpisodesResponse } from '../../../../viewmodel/response/EpisodesResponse';
import { CommonRequest } from '../../../../api/emby/CommonRequest';
import { MediaStream, PlaybackResponse } from '../../../../viewmodel/media/PlaybackResponse';
import StringUtil from '../../../../utils/StringUtil';
import { Logger } from '@ohos/common';
import { CommonStyles } from '../../../../styles/CommonStyles';
import { NextUpRequest } from '../../../../viewmodel/request/NextUpRequest';
import { NextUpResponse } from '../../../../viewmodel/response/NextUpResponse';
import to from '../../../../utils/to';
import { common } from '@kit.AbilityKit';
import { SeasonResponse, SeasonResponseItem } from '../../../../viewmodel/response/SeasonResponse';
import { ImageType } from '../../../../viewmodel/enum/ImageEnum';
import { PlayerParam } from '../../../../viewmodel/navigation-param/PlayerParam';
import { PreferencesManager } from '../../../../utils/PreferencesManager';
import ImageView from '../../../../view/ImageView';

@Builder
export function EmbyEpisodeDetailBuilder(name: string, param: Object) {
  EmbyEpisodeDetail({ param: param as Record<string, Object> })
}

interface MenuItem {
  value: string,
}

@Component
export struct EmbyEpisodeDetail {
  @Consume('navPathStack') navPathStack: NavPathStack;
  private preferencesManager?: PreferencesManager
  private mPlayerIndex: number = 0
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
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined // 当前集数详情
  @State mSeasons: SeasonResponse | undefined = undefined // 当前所有季详信息
  @State mSeasonDetail: EpisodeDetailResponse | undefined = undefined // 当前季详情
  @State mSeriesDetail: EpisodeDetailResponse | undefined = undefined // 当前整个剧集详情
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined // 当前剧集的所有集数
  @State mPlaybackInfo: PlaybackResponse | undefined = undefined // 当前剧集的播放信息
  @State videoDuring: number = 0; // 视频时长 毫秒
  @State playedDuring: number = 0; // 已播放时长
  @State showDetailContent: boolean = false; // 是否显示详情内容
  @State showTitle: boolean = false; // 是否显示标题
  episodeScroller: Scroller = new Scroller()
  @State @Watch('changeCurrentEpisodeIndex') mCurrentEpisodeIndex: number = 0
  @State mCurrentVideoType: string = ''; // video类
  mWindow: window.Window | undefined = undefined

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
      // 先获取NextUp
      const result = await to(this.doGetNextUp()).finally(() => {
      });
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
  isCurrentEpisodeHasPlayPercent() {
    return this.mEpisodeDetail?.UserData?.PlayedPercentage && this.mEpisodeDetail?.UserData?.PlayedPercentage > 0
  }

  // 滚动剧集到指定为止
  // 页面初始化的时候，最好延迟执行以下
  scrollToTargetEpisode() {
    // 从episodes中找到IndexNumber相同的条目，并获取其的index
    const indexInList = this.mEpisodesInfo?.Items?.findIndex(e => {
      return e.IndexNumber === this.mCurrentEpisodeIndex
    }) || 0
    this.episodeScroller?.scrollTo({
      xOffset: ( this.episodeWidth + 10 ) * indexInList - 5,
      yOffset: 0,
      animation: { duration: 1000, curve: this.curve }
    })
  }


  // 去播放影片
  gotoPlay(currentIndex: number | undefined) {
    const playerParam = new PlayerParam()
    const coverUrl = CommonRequest.getImageUrl({
      itemId: this.mSeriesDetail?.Id ||this.mEpisodeDetail?.Id ||  '',
      maxWidth: 800,
      imageType: ImageType.主要图片
    })
    if (this.mPlayerIndex === 0) {
      if (currentIndex && currentIndex > 0) {
        playerParam.videoType = 'list'
        playerParam.items = this.mEpisodesInfo?.Items
        playerParam.currentIndex = currentIndex
        playerParam.coverUrl = coverUrl
        this.navPathStack?.pushPathByName('Player', playerParam)
      } else {
        playerParam.videoType = this.mEpisodeDetail?.Type || ''
        playerParam.currentIndex = 0
        playerParam.item = this.mEpisodeDetail
        playerParam.coverUrl = coverUrl
        this.navPathStack?.pushPathByName('Player', playerParam)
      }
    } else {
      if (currentIndex && currentIndex > 0) {
        playerParam.videoType = 'list'
        playerParam.items = this.mEpisodesInfo?.Items
        playerParam.currentIndex = currentIndex
        playerParam.coverUrl = coverUrl
        this.navPathStack?.pushPathByName('IjkPlayer', playerParam)
      } else {
        playerParam.videoType = this.videoType || ''
        playerParam.itemId = this.itemId || ''
        playerParam.itemName = this.itemName || ''
        playerParam.coverUrl = coverUrl
        this.navPathStack?.pushPathByName('IjkPlayer', playerParam)
      }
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

        // 只有PlayedPercentage大于0的时候才显示进度条
        if (this.isCurrentEpisodeHasPlayPercent()) {
          Progress({ value: this.mEpisodeDetail?.UserData?.PlayedPercentage, total: 100, type: ProgressType.Ring })
            .width("25vp")
            .alignRules({
              'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
              'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
            })
            .color($r('app.color.main'))
            .margin({ right: "15vp", bottom: '15vp' })
            .backgroundColor($r('app.color.background_main'))
            .style({ strokeWidth: 5 })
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
      Logger.info("position", position.y + "")
      if (position?.y && position.y < -250) {
        this.showTitle = true
      } else {
        this.showTitle = false
      }
    })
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
      // 评分 + 时间
      this.RankAndTime()

      // 类型
      this.Genres()

      // 工作室
      this.Studio()

      // 播放按钮
      this.PlayButtonAndAction()

      // 简介
      this.Detail()

      // 季
      this.Season()

      // 剧集列表
      this.Episodes()

      // 导演 + 演员
      this.People()

      // 媒体信息
      this.MediaInfo()

      // 媒体格式
      this.MediaFormat()
    }.width("100%")
    .padding("10vp")
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  MediaInfo() {
    // 媒体信息
    if (this.mEpisodeDetail?.MediaStreams && this.mEpisodeDetail?.MediaStreams.length > 0) {
      Column() {
        Row() {
          Text($r('app.string.media_info'))
            .fontSize("16fp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800);
        }.width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .padding({ top: "10vp", bottom: "5vp" });

        Row() {
          Text(this.mEpisodeDetail?.Container)
            .normalText()
            .fontSize("12fp")
            .margin({ right: "10vp" });
          Text(StringUtil.formatSize(this.mEpisodeDetail?.Size || 0))
            .normalText()
            .fontSize("12fp")
            .margin({ right: "10vp" });
        };

        Text(this.mEpisodeDetail?.Path)
          .normalText()
          .fontSize("12fp")
          .margin({ right: "10vp", top: "5vp" });
      }.width("100%")
      .margin({ top: "10vp" })
      .alignItems(HorizontalAlign.Start);
    }
  }

  @Builder
  MediaFormat() {
    Scroll() {
      // 媒体格式
      Row() {
        if (this.mEpisodeDetail?.MediaStreams && this.mEpisodeDetail?.MediaStreams.length > 0) {
          ForEach(this.mEpisodeDetail?.MediaStreams?.filter(e => {
            return e.Type === 'Video' || e.Type === 'Audio' || e.Type === 'Subtitle'
          }), (stream: MediaStream) => {
            Column() {
              if (stream.Type === 'Video') {
                SymbolGlyph($r('sys.symbol.leica_effect_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'Audio') {
                SymbolGlyph($r('sys.symbol.headphones_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'EmbeddedImage') {
                SymbolGlyph($r('sys.symbol.info_circle_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'Subtitle') {
                SymbolGlyph($r('sys.symbol.textformat_size_square_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              }
              // 通用部分信息
              Text("type: " + stream.Type)
                .MediaFormatText()
              // Codec
              Text("Codec: " + stream.Codec)
                .MediaFormatText()
              // Video类型专有信息
              if (stream.Type === 'Video') { // 视频
                Text("Width: " + stream.Width)
                  .MediaFormatText()
                Text("Height: " + stream.Height)
                  .MediaFormatText()
                Text("AspectRatio: " + stream.AspectRatio)
                  .MediaFormatText()
                Text("BitRate: " + StringUtil.formatSize(stream.BitRate))
                  .MediaFormatText()
                Text("AverageFrameRate: " + stream.AverageFrameRate)
                  .MediaFormatText()
                Text("RealFrameRate: " + stream.RealFrameRate)
                  .MediaFormatText()
                Text("Profile: " + stream.Profile)
                  .MediaFormatText()
                Text("VideoRange: " + stream.VideoRange)
                  .MediaFormatText()
                Text("IsInterlaced: " + stream.IsInterlaced)
                  .MediaFormatText()
                Text("IsDefault: " + stream.IsDefault)
                  .MediaFormatText()
                Text("IsForced: " + stream.IsForced)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + stream.IsHearingImpaired)
                  .MediaFormatText()
              } else if (stream.Type === 'Audio') { // 音频
                Text("Language: " + stream.Language)
                  .MediaFormatText()
                Text("ChannelLayout: " + stream.ChannelLayout)
                  .MediaFormatText()
                Text("BitRate: " + StringUtil.formatSize(stream.BitRate))
                  .MediaFormatText()
                Text("Channels: " + stream.Channels)
                  .MediaFormatText()
                Text("SampleRate: " + stream.SampleRate)
                  .MediaFormatText()
                Text("IsDefault: " + stream.IsDefault)
                  .MediaFormatText()
                Text("IsForced: " + stream.IsForced)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + stream.IsHearingImpaired)
                  .MediaFormatText()
                Text("Profile: " + stream.Profile)
                  .MediaFormatText()
                Text("Protocol: " + stream.Protocol)
                  .MediaFormatText()
              } else if (stream.Type === 'Subtitle') { // 字幕
                Text("Title: " + stream.Title)
                  .MediaFormatText()
                Text("DisplayTitle: " + stream.DisplayTitle)
                  .MediaFormatText()
                Text("DisplayLanguage: " + stream.DisplayLanguage)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + String(stream.IsHearingImpaired))
                  .MediaFormatText()
                Text("IsDefault: " + String(stream.IsDefault))
                  .MediaFormatText()
                Text("IsForced: " + String(stream.IsForced))
                  .MediaFormatText()
                Text("Index: " + String(stream.Index))
                  .MediaFormatText()
                Text("IsExternal: " + String(stream.IsExternal))
                  .MediaFormatText()
                Text("SupportsExternalStream: " + String(stream.SupportsExternalStream))
                  .MediaFormatText()
                Text("Protocol: " + stream.Protocol)
                  .MediaFormatText()
                Text("SubtitleLocationType: " + stream.SubtitleLocationType)
                  .MediaFormatText()
              }
            }
            .borderRadius(10)
            .backgroundColor($r('app.color.background_main_3'))
            .padding(10)
            .margin({ right: "10vp" })
            .alignItems(HorizontalAlign.Start)
          })
        }
      }
      .margin({ top: 10 })
      .alignItems(VerticalAlign.Top)
    }.scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }

  @Builder
  RankAndTime() {
    // 评分 + 时间
    Row() {
      if (this.mSeriesDetail?.CommunityRating) {
        // 评分
        Row() {
          SymbolGlyph($r('sys.symbol.star_fill'))
            .normalSymbolGlyph()
            .margin({ right: "2vp" })
          Text(this.mSeriesDetail?.CommunityRating + "")
            .normalText()
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .margin({ right: "10vp" })
      }
      // 时间
      Row() {
        Text(StringUtil.getYearFromISODate(this.mSeriesDetail?.PremiereDate))
          .normalText()
        if (this.mSeriesDetail?.EndDate &&
          StringUtil.getYearFromISODate(this.mSeriesDetail?.EndDate) !==
          StringUtil.getYearFromISODate(this.mSeriesDetail?.PremiereDate)) {
          Text(" - " + StringUtil.getYearFromISODate(this.mSeriesDetail?.EndDate))
            .normalText()
        }
      }.margin({ right: "10vp" })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)

      if (this.mEpisodeDetail?.Size) {
        // 影片时长
        Row() {
          Text(StringUtil.formatTime(this.mEpisodeDetail?.RunTimeTicks))
            .normalText()
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .margin({ right: "10vp" })

      }
    }
    .normalContentRow()
  }

  @Builder
  Genres() {
    // 类型
    Row() {
      if (this.mSeriesDetail?.Genres && this.mSeriesDetail?.Genres.length > 0) {
        // 把Genres转化为字符串，用,分隔
        Text(this.mSeriesDetail?.Genres?.join(','))
          .fontSize("12fp")
          .fontColor($r('app.color.text_tip'))
      }
    }
    .normalContentRow()
  }

  @Builder
  Studio() {
    // 工作室
    Row() {
      if (this.mSeriesDetail?.Studios && this.mSeriesDetail?.Studios.length > 0) {
        // 把Studios转化为字符串，用,分隔
        Text(this.mSeriesDetail?.Studios?.map(o => o.Name).join(','))
          .fontSize("12fp")
          .fontColor($r('app.color.text_tip'))
      }
    }
    .normalContentRow()
  }

  @Builder
  PlayButtonAndAction() {
    // 播放按钮
    Row() {
      Button({ type: ButtonType.Normal }) {
        Row() {
          SymbolGlyph($r('sys.symbol.play_fill'))
            .normalSymbolGlyph()
            .fontSize("16fp")
            .fontColor([$r('app.color.text_light')])
            .margin({ right: "5vp" })
          Text(this.isCurrentEpisodeHasPlayPercent() ? $r('app.string.continue_play2') : $r('app.string.start_play'))
            .fontSize("16fp")
            .fontWeight(800)
            .fontColor($r('app.color.text_light'))
            .padding("10vp")
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
      }
      .width("200vp")
      .buttonStyle(ButtonStyleMode.EMPHASIZED)
      .borderRadius("8vp")
      .onClick(() => {
        this.gotoPlay(this.mCurrentIndex)
      })

      Row() {
        // 是否已观看
        SymbolGlyph(this.mEpisodeDetail?.UserData?.Played ? $r('sys.symbol.checkmark_circle_fill') :
        $r('sys.symbol.checkmark_circle'))
          .fontSize("20fp")
          .fontColor(this.mEpisodeDetail?.UserData?.Played ? [$r('app.color.main')] : [$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .clickEffect(CommonStyles.itemClickEffect)
          .onClick(async () => {
            this.doChangePlayed(!this.mEpisodeDetail?.UserData?.Played).then(() => {
              this.doGetCurrentEpDetail()
              this.doGetShowsEpisodes()
            })
          })
        // 是否收藏
        SymbolGlyph(this.mEpisodeDetail?.UserData?.IsFavorite ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
          .fontSize("20fp")
          .fontColor(this.mEpisodeDetail?.UserData?.IsFavorite ? [$r('app.color.main')] : [$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .clickEffect(CommonStyles.itemClickEffect)
          .onClick(async () => {
            this.doChangeFavorite(!this.mEpisodeDetail?.UserData?.IsFavorite).then(() => {
              this.doGetCurrentEpDetail()
            })
          })
      }
      .flexGrow(1)
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }

  PeopleModel() {
    return this.mSeriesDetail?.People || this.mEpisodeDetail?.People || [];
  }

  @Builder
  People() {
    // 导演 + 演员
    if (this.PeopleModel().length > 0) {
      Column() {
        Row() {
          Text($r('app.string.actor'))
            .fontSize("16fp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800);
        }.width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .padding({ top: "10vp", bottom: "5vp" });

        Scroll() {
          Row() {
            ForEach(this.PeopleModel(), (person: Person) => {
              Column() {
                Image(CommonRequest.getImageUrl({
                  itemId: person.Id || '',
                  maxWidth: 200,
                  imageType: ImageType.主要图片
                }))
                  .width("90vp")
                  .height("120vp")
                  .alt($r('app.media.ic_no_image_9_16'))
                  .objectFit(ImageFit.Cover)
                  .margin({ bottom: "5vp" })
                  .borderRadius("5vp");
                Text(person.Name)
                  .fontColor($r('app.color.text_main'))
                  .fontSize("12vp")
                  .fontWeight(200)
                  .margin({ bottom: "5vp" })
                  .width("90vp")
                  .textAlign(TextAlign.Center)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
                Text(person.Role)
                  .fontSize("10fp")
                  .fontColor($r('app.color.text_tip'))
                  .width("90vp")
                  .maxLines(1)
                  .textAlign(TextAlign.Center)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
              }
              .margin({ right: "10vp" })
              .alignItems(HorizontalAlign.Start)
              .clickEffect(CommonStyles.itemClickEffect)
              .onClick(() => {
                const params: Record<string, Object> = {
                  "personId": person?.Id + "",
                }
                this.navPathStack?.pushPathByName('PersonDetailPage', params)
              })
            })
          }
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.Start)
          .margin({ bottom: "5vp" })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }.width("100%")
      .alignItems(HorizontalAlign.Start)
      .margin({ top: "10vp" })
    }
  }

  @Builder
  Episodes() {
    // 剧集列表
    if (this.mEpisodesInfo?.Items && this.mEpisodesInfo?.Items.length > 0) {
      Scroll(this.episodeScroller) {
        Row() {
          ForEach(this.mEpisodesInfo?.Items, (item: Item) => {
            Column() {
              Stack() {
                Image(CommonRequest.getImageUrl({
                  itemId: item.Id || '',
                  maxWidth: 800,
                  imageType: ImageType.主要图片
                }))
                  .alt($r('app.media.ic_no_image_16_9'))
                  .width("100%")
                  .height("100%")
                  .objectFit(ImageFit.Cover)
                  .borderWidth(this.mCurrentEpisodeIndex === item.IndexNumber ? "2vp" : "0")
                  .borderColor($r('app.color.main'))
                  .borderRadius("5vp");
                if (item?.UserData?.PlayedPercentage &&
                  item?.UserData?.PlayedPercentage > 0) {
                  Flex({ alignItems: ItemAlign.End, justifyContent: FlexAlign.End }) {
                    Progress({
                      value: item?.UserData?.PlayedPercentage,
                      total: 100,
                      type: ProgressType.Ring
                    })
                      .width("16vp")
                      .color($r('app.color.main'))
                      .margin({ right: "5vp", bottom: '5vp' })
                      .backgroundColor($r('app.color.background_main'))
                      .style({ strokeWidth: 3 });
                  }.width("100%").height("100%");
                }
                if (item?.UserData?.Played) {
                  Flex({ alignItems: ItemAlign.Start, justifyContent: FlexAlign.End }) {
                    SymbolGlyph($r('sys.symbol.checkmark_circle_fill'))
                      .fontSize("16fp")
                      .fontColor([$r('app.color.main')])
                      .margin({ right: "5vp", top: '5vp' });
                  }.width("100%").height("100%");
                }
              }
              .width(this.episodeWidth)
              .height(135)
              .borderRadius("5vp")
              .margin({ bottom: "5vp" })
              .clickEffect(CommonStyles.itemClickEffect)
              .onClick(() => {
                this.itemId = item.Id
                this.mCurrentIndex = item.IndexNumber
                this.doGetCurrentEpDetail()
              })

              Text(`${item.IndexNumber || '-'}.${item.Name}`)
                .fontColor($r('app.color.text_main'))
                .fontSize(12)
                .padding({ left: '2vp' })
                .maxLines(2)
                .margin({left: 3, right: 3})
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width(230)
            }
            .margin({ right: 10 })
            .alignItems(HorizontalAlign.Start);
          })
        }
        .alignItems(VerticalAlign.Top)
        .justifyContent(FlexAlign.Start)
        .margin({ bottom: "5vp", top: "5vp" });
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None);
    }
  }

  @Builder
  Season() {
    // 第几季
    Row() {
      if (this.mSeasons?.Items && this.mSeasons.Items?.length > 0) {
        Select(this.mSeasons?.Items?.map<MenuItem>(item => {
          return {
            value: item.Name || ''
          }
        }))
          .controlSize(ControlSize.SMALL)
          .selected(this.mSeasons?.Items?.findIndex(item => {
            return this.seasonId === item.Id
          }))
          .value(this.mSeasons?.Items?.find((item) => {
            return this.seasonId === item.Id
          })?.Name || '')
          .font({ size: 16, weight: 800 })
          .fontColor($r('app.color.text_main'))
          .selectedOptionFont({ size: 12, weight: 200 })
          .optionFont({ size: 12, weight: 200 })
          .space(2)
          .arrowPosition(ArrowPosition.END)
          .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
          .optionWidth(150)
          .onSelect(async (index: number, text?: string | undefined) => {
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

          })
          .margin({ left: 0 })
      }
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }

  @Builder
  Detail() {
    // 简介
    Row() {
      if (this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview) {
        Text(this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview)
          .fontSize("12fp")
          .fontColor($r('app.color.text_main'))
          .lineHeight("20vp")
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
    }
    .normalContentRow()
    .margin({ top: "10vp" })
    .onClick(() => this.showDetailContent = true)
    .bindSheet($$this.showDetailContent, this.detailContentSheet(), this.sheetOption)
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

@Extend(Text)
function MediaFormatText() {
  // DisplayTitle
  .fontSize("10fp")
  .margin({ bottom: "3vp" })
}

@Extend(Text)
function normalText() {
  .fontColor($r('app.color.text_main'))
  .fontSize("14vp")
}

@Extend(SymbolGlyph)
function normalSymbolGlyph() {
  .fontColor([$r('app.color.text_main')])
  .fontSize("14vp")
}

@Extend(Row)
function normalContentRow() {
  .width("100%")
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .margin({ bottom: "5vp" })
}
