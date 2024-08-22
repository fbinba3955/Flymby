/**
 * 剧集详情信息页面
 */
import router from '@ohos.router';
import { Common } from '../../../api/Common';
import { curves, LengthUnit } from '@kit.ArkUI'
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import UiUtils from '../../../utils/UiUtil';
import { Item, ResumesResponse } from '../../../viewmodel/home/ResumesResponse';
import { EpisodesRequest } from '../../../viewmodel/request/EpisodesRequest';
import window from '@ohos.window';
import { ShowsEpisodesRequest } from '../../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodeDetailResponse, Person } from '../../../viewmodel/response/EpisodeDetailResponse';
import { EpisodesResponse } from '../../../viewmodel/response/EpisodesResponse';
import { CommonRequest } from '../../../api/emby/CommonRequest';
import { MediaStream, PlaybackResponse } from '../../../viewmodel/media/PlaybackResponse';
import StringUtil from '../../../utils/StringUtil';
import { Logger } from '@ohos/common';
import DeviceUtil from '../../../utils/DeviceUtil';


@Builder
export function EmbyEpisodeDetailBuilder(name: string, param: Object) {
  EmbyEpisodeDetail({ param: param as Record<string, Object> })
}

@Component
export struct EmbyEpisodeDetail {
  @Consume('navPathStack') navPathStack:NavPathStack;
  curve = curves.interpolatingSpring(10, 1, 228, 30) //创建一个阶梯曲线
  param: Record<string, Object> = {}
  @State itemId: string | undefined = undefined
  @State resumeInfo: Item | undefined = undefined
  @State from: string = 'resume' // 从哪里来到这个页面
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined // 当前集数详情
  @State mSeriesDetail: EpisodeDetailResponse | undefined = undefined // 当前剧集详情
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined
  @State mPlaybackInfo: PlaybackResponse | undefined = undefined
  @State videoDuring: number = 0; // 视频时长 毫秒
  @State playedDuring: number = 0; // 已播放时长
  @State showDetailContent: boolean = false; // 是否显示详情内容
  @State showTitle: boolean = false; // 是否显示标题
  episodeScroller: Scroller = new Scroller()

  aboutToAppear(): void {
    UiUtils.changeOrientation(getContext(this), true, window.Orientation.UNSPECIFIED)
    this.itemId = this.param['itemId'] as string
    this.resumeInfo = this.param['resumeInfo'] as Item
    this.doGetCurrentEpDetail()
    this.doGetShowsEpisodes()
    this.getPlaybackInfo()
  }

  aboutToDisappear(): void {
    UiUtils.changeOrientation(getContext(this), false, window.Orientation.UNSPECIFIED)
  }

  async doGetShowsEpisodes() {
    const params: ShowsEpisodesRequest = {
      ItemId: this.itemId || '',
      UserId: Common.getUserId(),
      SeasonId: this.resumeInfo?.SeasonId || '',
      EnableUserData: 'true'
    }
    const response: ResponseResult = await MediaRequest.getShowsEpisodes(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      return
    }
    this.mEpisodesInfo = response?.data as EpisodesResponse
  }

  async doGetCurrentEpDetail() {
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.itemId || ''
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取当前集数详情失败")
      return
    }
    this.mEpisodeDetail = response?.data as EpisodeDetailResponse
    setTimeout(() => {
      this.scrollToTargetEpisode()
    }, 500);
    if (this.mEpisodeDetail?.SeriesId) {
      this.doGetSeriesDetail(this.mEpisodeDetail?.SeriesId)
    }
  }

  async doGetSeriesDetail(SeriesId: string) {
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: SeriesId
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集详情失败")
      return
    }
    this.mSeriesDetail = response?.data as EpisodeDetailResponse
  }

  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.getPlaybackInfo(this.itemId || '')
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return
    }
    this.mPlaybackInfo = response.data as PlaybackResponse
  }

  // 滚动剧集到指定为止
  // 页面初始化的时候，最好延迟执行以下
  scrollToTargetEpisode() {
    const currentEpisodesIndex = this.mEpisodeDetail?.IndexNumber || 0
    // 从episodes中找到IndexNumber相同的条目，并获取其的index
    const indexInList = this.mEpisodesInfo?.Items?.findIndex(e => {
      return e.IndexNumber === currentEpisodesIndex
    }) || 0
    this.episodeScroller?.scrollTo({
      xOffset: 170 * indexInList,
      yOffset: 0,
      animation: { duration: 1000, curve: this.curve }
    })
  }

  // 头部布局
  @Builder
  headerView() {
    Stack() {
      Image(CommonRequest.getImageUrl({
        itemId: this.mEpisodeDetail?.Id || '',
        maxWidth: 800,
        imageType: 'Primary'
      }))
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.ic_no_image_16_9'))
        .height("100%")
        .width("100%")
      RelativeContainer() {
        Column() {
          Text(this.mEpisodeDetail?.SeriesName)
            .fontColor($r('app.color.text_light'))
            .fontSize("20fp")
            .fontWeight(800)
          Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mEpisodeDetail?.IndexNumber} - ${this.mEpisodeDetail?.Name}`)
            .fontColor($r('app.color.text_light'))
            .fontSize("12fp")
            .margin({ top: "5vp" })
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
        itemId: this.mEpisodeDetail?.SeriesId || '',
        maxWidth: 400,
        imageType: 'Primary'
      }))
        .width("90vp")
        .height("120vp")
        .alt($r('app.media.ic_no_image_9_16'))
        .objectFit(ImageFit.Cover)
        .margin({ bottom: "5vp", right: "10vp" })
        .borderRadius("5vp")
      Column() {
        Text(this.mEpisodeDetail?.SeriesName)
          .fontColor($r('app.color.text_main'))
          .fontSize("14fp")
        Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mEpisodeDetail?.IndexNumber} - ${this.mEpisodeDetail?.Name}`)
          .fontColor($r('app.color.text_main'))
          .fontSize("12fp")
          .margin({ top: "5vp" })
        Text(this.mEpisodeDetail?.Overview)
          .fontSize("12fp")
          .lineHeight("16fp")
          .fontColor($r('app.color.text_tip'))
          .margin({ top: "5vp" })
      }.flexGrow(1)
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)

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
    preferType: SheetType.CENTER,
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
      this.PlayButton()

      // 简介
      this.Detail()

      // 第几季
      this.Season()

      // 剧集列表
      this.Episodes()

      // 导演 + 演员
      this.People()

      // 媒体信息
      this.MediaInfo()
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
        Text(this.mEpisodeDetail?.ProductionYear + " - ")
          .normalText()
        if (this.mEpisodeDetail?.EndDate) {
          Text(StringUtil.getYearFromISODate(this.mEpisodeDetail?.EndDate))
            .normalText()
        } else {
          Text($r('app.string.now'))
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
  PlayButton() {
    // 播放按钮
    Row() {
      Button({ type: ButtonType.Normal }) {
        Row() {
          SymbolGlyph($r('sys.symbol.play_fill'))
            .normalSymbolGlyph()
            .fontSize("16fp")
            .fontColor([$r('app.color.text_light')])
            .margin({ right: "5vp" })
          Text($r('app.string.continue_play2'))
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
        UiUtils.toast('播放')
      })
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }

  @Builder
  People() {
    // 导演 + 演员
    if (this.mEpisodeDetail?.People && this.mEpisodeDetail?.People.length > 0) {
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
            ForEach(this.mEpisodeDetail?.People, (person: Person) => {
              Column() {
                Image(CommonRequest.getImageUrl({
                  itemId: person.Id || '',
                  maxWidth: 200,
                  imageType: 'Primary'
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
                  .fontWeight(400)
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
              .alignItems(HorizontalAlign.Center);
            });
          }
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Start)
          .margin({ bottom: "5vp" });
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off);
      }.width("100%")
      .margin({ top: "10vp" });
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
                  maxWidth: 400,
                  imageType: 'Primary'
                }))
                  .alt($r('app.media.ic_no_image_16_9'))
                  .width("100%")
                  .height("100%")
                  .objectFit(ImageFit.Cover)
                  .borderRadius("5vp");
                if (this.mEpisodeDetail?.IndexNumber === item.IndexNumber &&
                  this.mEpisodeDetail?.UserData?.PlayedPercentage &&
                  this.mEpisodeDetail?.UserData?.PlayedPercentage > 0) {
                  Flex({ alignItems: ItemAlign.End, justifyContent: FlexAlign.End }) {
                    Progress({
                      value: this.mEpisodeDetail?.UserData?.PlayedPercentage,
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

              }
              .width("160vp")
              .height("90vp")
              .borderRadius("5vp")
              .margin({ bottom: "5vp" });

              Text(`${item.IndexNumber || '-'}.${item.Name}`)
                .fontColor($r('app.color.text_main'))
                .fontSize("10vp")
                .padding({ left: '2vp' })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width("160vp");
            }
            .margin({ right: "10vp" })
            .alignItems(HorizontalAlign.Start);
          });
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
      if (this.mEpisodeDetail?.SeasonName) {
        Text(this.mEpisodeDetail?.SeasonName)
          .fontSize("16fp")
          .fontColor($r('app.color.text_main'))
          .fontWeight(800);
      }
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }

  @Builder
  Detail() {
    // 简介
    Row() {
      if (this.mEpisodeDetail?.Overview) {
        Text(this.mEpisodeDetail?.Overview)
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
    Flex({direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.End}) {
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize("20fp")
          .margin({right: "20vp"})
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.mEpisodeDetail?.SeriesName)
            .fontSize("16vp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800)
            .margin({ bottom: "2vp" })
          Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mEpisodeDetail?.IndexNumber} - ${this.mEpisodeDetail?.Name}`)
            .fontSize("12vp")
            .fontColor($r('app.color.text_tip'))
        }.alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.End)
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .padding({top: "10vp", bottom: "10vp", left: "20vp", right: "20vp"})
      Flex()
        .width("100%")
        .height("1px")
        .backgroundColor($r('app.color.text_tip'))
    }
    .width("100%")
    .height(DeviceUtil.cutoutAreaHeightFromTop + 65)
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
        .align(Alignment.Top)
        .width("100%")
        .height("100%")
        // 设置底部绘制延伸到导航条
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .alignSelf(ItemAlign.Start)
        .padding({ bottom: '500vp' })

        if (this.showTitle) {
          this.ToolbarTitle()
        }
      }
      .width("100%")
      .height("100%")
    }
    .hideTitleBar(true)
  }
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
