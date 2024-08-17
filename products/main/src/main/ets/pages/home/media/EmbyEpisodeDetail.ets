/**
 * 剧集详情信息页面
 */
import router from '@ohos.router';
import { Common } from '../../../api/Common';
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import UiUtils from '../../../utils/UiUtil';
import { Item, ResumesResponse } from '../../../viewmodel/home/ResumesResponse';
import { EpisodesRequest } from '../../../viewmodel/request/EpisodesRequest';
import window from '@ohos.window';
import { ShowsEpisodesRequest } from '../../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodeDetailResponse } from '../../../viewmodel/response/EpisodeDetailResponse';
import { EpisodesResponse } from '../../../viewmodel/response/EpisodesResponse';
import { CommonRequest } from '../../../api/emby/CommonRequest';
import { PlaybackResponse } from '../../../viewmodel/media/PlaybackResponse';


@Entry
@Component
struct EmbyEpisodeDetail {
  routerParams: Record<string, Object> = router.getParams() as Record<string, Object>; // 获取传递过来的参数对象
  @State itemId: string = this.routerParams['itemId'] as string
  @State resumeInfo: Item | undefined = this.routerParams['resumeInfo'] as Item
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined
  @State mPlaybackInfo: PlaybackResponse | undefined = undefined
  @State videoDuring: number = 0; // 视频时长 毫秒
  @State playedDuring: number = 0; // 已播放时长

  aboutToAppear(): void {
    UiUtils.changeOrientation(getContext(this), true, window.Orientation.UNSPECIFIED)
    this.doGetDetail()
    this.doGetShowsEpisodes()
    this.getPlaybackInfo()
  }

  aboutToDisappear(): void {
    UiUtils.changeOrientation(getContext(this), false, window.Orientation.UNSPECIFIED)
  }

  async doGetShowsEpisodes() {
    const params: ShowsEpisodesRequest = {
      ItemId: this.itemId,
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

  async doGetDetail() {
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.itemId
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取详情失败")
      return
    }
    this.mEpisodeDetail = response?.data as EpisodeDetailResponse
  }


  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.getPlaybackInfo(this.itemId)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return
    }
    this.mPlaybackInfo = response.data as PlaybackResponse
  }

  // 头部布局
  @Builder
  headerView() {
    Stack(){
      Image(CommonRequest.getImageUrl({
        itemId: this.mEpisodeDetail?.Id || '',
        maxWidth: 800,
        imageType: 'Primary'
      }))
        .objectFit(ImageFit.Cover)
        .alt($r('app.media.ic_no_image_16_9'))
        .height("100%")
        .width("100%")
      RelativeContainer(){
        Column(){
          Text(this.mEpisodeDetail?.SeriesName)
            .fontColor($r('app.color.text_light'))
            .fontSize("20fp")
          Text(`S${this.mEpisodeDetail?.ParentIndexNumber}:E${this.mEpisodeDetail?.IndexNumber} - ${this.mEpisodeDetail?.Name}`)
            .fontColor($r('app.color.text_light'))
            .fontSize("12fp")
            .margin({top: "5vp"})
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
        .backgroundImageSize({width: '100%', height: '100%'})

        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontColor([$r('app.color.text_light')])
          .fontSize("20fp")
          .alignRules({
            'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
            'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          })
          .margin({left: "20vp", top: "30vp"})
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            router.back()
          })
      }
    }
  }

  build() {
    Column() {
      this.headerView()
      Progress({ value: this.playedDuring, total: this.videoDuring || 100, type: ProgressType.Linear })
        .style({ strokeWidth: 3, enableSmoothEffect: false })
        .margin({ left: "10vp", right: "10vp" })
        .layoutWeight(1)
    }
    .height("30%")
    .width("100%")
    .backgroundColor(Color.Orange)
    // 设置底部绘制延伸到导航条
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }
}