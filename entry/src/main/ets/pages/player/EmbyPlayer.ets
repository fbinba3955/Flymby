import { PlayerParam } from "../../viewmodel/navigation-param/PlayerParam";
import { VideoPlayerParam, VideoPlayerView } from "@ohos/common";
import { EpisodesItem } from "../../viewmodel/response/EpisodesResponse";
import { EpisodeDetailResponse } from "../../viewmodel/response/EpisodeDetailResponse";
import ResponseResult from "../../api/ResponseResult";
import { MediaRequest } from "../../api/emby/MediaRequest";
import { Global } from "../../constants/Global";
import { Common } from '../../api/Common';
import { AppUtil, LogUtil, ToastUtil } from "@pura/harmony-utils";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import { PlayUrlParams } from "../../viewmodel/media/PlayUrlParams";
import UiUtils from "../../utils/UiUtil";
import { doReportPlay, doReportProgress, doReportStop } from "./ReportUtil";
import { PlayerStatus } from "@ohos/common/src/main/ets/video/model";
import to from "../../utils/to";
import { common } from "@kit.AbilityKit";

@Builder
export function EmbyPlayerBuilder(name: string, playerParam: PlayerParam) {
  EmbyPlayer({ param: playerParam })
}

@Component
struct EmbyPlayer {
  build() {
    NavDestination() {
      Stack() {
        // 最底层，播放视频 - 使用wlmedia的XComponent
        VideoPlayerView({
          param: this.currentVideoParam,
          doReportPlay: (time): void => this.doReportPlay(time),
          doReportProgress: (value: number, playStatus: PlayerStatus): void => this.doReportProgress(value, playStatus),
          doReportStop: (time): void => this.doReportStop(time),
          doLastEpisode: () => {
            if (this.mCurrentIndex > 1) {
              this.mCurrentIndex -= 1 // 上一集
            }
          },
          doNextEpisode: () => {
            if (this.mCurrentIndex < (this.mEpisodeList?.length || 0) - 1) {
              this.mCurrentIndex += 1 // 下一集
            }
          },
        })
      }
      .width("100%")
      .height("100%")
      .backgroundColor($r('app.color.background_dark'))
    }
    .hideTitleBar(true)
    .onShown(() => {
      this.onShown()
    })
    .onHidden(() => {
      this.onHidden()
    })
    .onWillAppear(() => {
      this.onWillAppear()
    })
    .onWillDisappear(() => {
      this.onWillDisappear()
    })
  }

  // 路由相关
  param: PlayerParam = new PlayerParam()
  @Consume('navPathStack') navPathStack: NavPathStack

  @State mUIAbilityContext?: common.UIAbilityContext = undefined

  // 组件相关
  mLoadingDialogId: string = '' // loading dialog id
  // 播放相关
  @State currentVideoParam: VideoPlayerParam = new VideoPlayerParam()
  @State videoType: string = 'Series' // 视频类型，Series, Movie, Single, List
  @State mEpisodeList: EpisodesItem[] | undefined = undefined // 待播放剧集列表
  @State mCurrentEpisodeInfo: EpisodesItem | undefined = undefined // 当前剧集信息
  @State mPlaybackInfo: PlaybackResponse | undefined = undefined // 播放信息
  @State @Watch('watchCurrentIndexChange') mCurrentIndex: number = 0 // 当前剧集索引

  // -------- 逻辑内容 ---------

  onWillAppear() {
    this.init()
  }

  onWillDisappear() {
    AppUtil.setWindowKeepScreenOn(false)
  }

  onShown() {
    // 屏幕常亮
    AppUtil.setWindowKeepScreenOn(true)
  }

  onHidden() {
    AppUtil.setWindowKeepScreenOn(false)
  }

  init() {
    this.videoType = this.param.videoType || ''
    if (this.videoType === 'list') { // 播放列表
      this.mEpisodeList = this.param.items
      this.mCurrentIndex = this.param.currentIndex || 0 // 触发watch
    } else if (this.videoType === 'single') { // 单视频
      this.currentVideoParam = {
        mediaUrl: this.param.mediaUrl,
        itemName: this.param.itemName || '',
        subName: this.param.subName,
        canLast: false,
        canNext: false,
        playerType: this.param.playerType,
      }
    } else if (this.videoType === 'Movie') { // 电影
      const detail = this.param.item as EpisodeDetailResponse
      this.playMovie(detail)
    } else if (this.videoType === 'Music') { // 音乐

    }
  }

  // 播放剧集切换时，触发
  // 开始播放的时候，可以从0切换到1，也能触发播放
  async watchCurrentIndexChange() {
    if (this.mCurrentIndex > 0) {
      // 重新设置PlayerParam
      this.mCurrentEpisodeInfo = this.mEpisodeList?.find(ele => ele.IndexNumber === this.mCurrentIndex) as EpisodesItem
      let _playedPercentage = 0 // 播放进度
      if (this.mCurrentEpisodeInfo) {
        _playedPercentage = this.mCurrentEpisodeInfo?.UserData?.PlayedPercentage || 0
      }
      const _result = await to(this.getPlaybackInfo(this.mCurrentEpisodeInfo.Id).finally(() => {
      }))
      if (_result.error) {
        return;
      }
      this.mPlaybackInfo = _result.result as PlaybackResponse
      const _mediaUrl = this.createMediaUrl(this.mPlaybackInfo, this.mCurrentEpisodeInfo.Id)
      // 如果视频地址存在
      if (_mediaUrl) {
        const _itemName =
          `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
        const _subName = this.mCurrentEpisodeInfo?.Name
        // 拼装视频播放参数
        this.currentVideoParam = {
          mediaUrl: _mediaUrl,
          itemName: _itemName,
          itemId: this.mCurrentEpisodeInfo.Id,
          subName: _subName,
          lastPlayedPercent: _playedPercentage,
          playerType: this.param.playerType,
          canLast: this.mCurrentIndex - 1 > 0, // 是否可以上一个
          canNext: this.mCurrentIndex - 1 < (this.mEpisodeList?.length || 0) - 1, // 是否可以下一个
        }
      } else {
        ToastUtil.showToast("无可播放资源");
        LogUtil.error("无可播放资源，无法播放剧集: " + this.mCurrentEpisodeInfo?.Name);
      }
    }
  }

  // 构建电影模式相关数据
  async playMovie(detail: EpisodeDetailResponse) {
    let _playedPercentage = 0 // 播放进度
    if (this.mCurrentEpisodeInfo) {
      _playedPercentage = detail?.UserData?.PlayedPercentage || 0
    }
    const movieId = detail.Id
    const _result = await to(this.getPlaybackInfo(movieId).finally(() => {
    }))
    if (_result.error) {
      return;
    }
    this.mPlaybackInfo = _result.result as PlaybackResponse
    const _mediaUrl = this.createMediaUrl(this.mPlaybackInfo, movieId)
    // 如果视频地址存在
    if (_mediaUrl) {
      const _itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      // 拼装视频播放参数
      this.currentVideoParam = {
        mediaUrl: _mediaUrl,
        itemName: detail?.Name || '未知影片',
        itemId: movieId,
        lastPlayedPercent: _playedPercentage,
        playerType: this.param.playerType,
        canLast: false, // 是否可以上一个
        canNext: false, // 是否可以下一个
      }
    } else {
      ToastUtil.showToast("无可播放资源");
      LogUtil.error("无可播放资源，无法播放剧集: " + this.mCurrentEpisodeInfo?.Name);
    }
  }

  // 获取播放信息
  async getPlaybackInfo(itemId: string): Promise<PlaybackResponse> {
    UiUtils.showLoadingDialog()
    const response: ResponseResult = await MediaRequest.postPlaybackInfo(itemId || '')
    UiUtils.hideLoadingDialog()
    if (response.errorCode !== 0) {
      ToastUtil.showToast("获取播放信息失败")
      throw new Error("获取播放信息失败: " + response.errorMsg);
    }
    return response.data as PlaybackResponse
  }

  // 创建视频播放地址
  createMediaUrl(playbackInfo: PlaybackResponse, itemId: string) {
    let _mediaUrl: string | undefined = undefined
    if (playbackInfo?.MediaSources?.length > 0) { // 这个地方应该能获取到多个视频源
      const firstMediaSource: MediaSource = playbackInfo.MediaSources[0]
      const directUrl = firstMediaSource.DirectStreamUrl
      if (directUrl) {
        _mediaUrl = MediaRequest.getEmbyBaseUrl() + directUrl
      } else {
        const playUrlParam: PlayUrlParams = {
          PlaySessionId: playbackInfo?.PlaySessionId,
          api_key: Global.currentServerInfo?.accessToken,
          MediaSourceId: firstMediaSource.Id,
          ItemId: itemId,
          DeviceId: Common.embyDeviceId,
          Container: firstMediaSource.Container
        }
        _mediaUrl = MediaRequest.getPlayUrl(playUrlParam)
      }
      LogUtil.info('playbackInfo', JSON.stringify(this.mPlaybackInfo))
      LogUtil.info("mediaUrl", _mediaUrl)
    } else {
      ToastUtil.showToast("无可播放资源")
    }
    return _mediaUrl
  }

  // 上报播放开始
  doReportPlay(time: number) {
    this.mPlaybackInfo && this.param.itemId && doReportPlay(this.mPlaybackInfo, this.param.itemId, time)
  }

  // 上报播放进度
  doReportProgress(value: number, playStatus: PlayerStatus) {
    this.mPlaybackInfo && this.param.itemId &&
    doReportProgress(this.mPlaybackInfo, this.param.itemId, value, playStatus)
  }

  // 上报播放结束
  doReportStop(time: number) {
    this.mPlaybackInfo && this.param.itemId && doReportStop(this.mPlaybackInfo, this.param.itemId, time)
  }
}
