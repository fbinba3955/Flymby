import { PlayerParam } from "../../viewmodel/navigation-param/PlayerParam";
import { SubTitleInfo, VideoPlayerParam, VideoPlayerView } from "@ohos/common";
import { EpisodesItem } from "../../viewmodel/response/EpisodesResponse";
import { EpisodeDetailResponse, MediaStream } from "../../viewmodel/response/EpisodeDetailResponse";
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
import StringUtil from "../../utils/StringUtil";
import { SubTitleData } from "../../viewmodel/media/SubTitleData";
import { PreferencesManager } from "@ohos/common/src/main/ets/utils/PreferencesManager";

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
          param: this.currentVideoParam, // 视频播放参数 - 通过这个控制播放器播放内容
          doReportPlay: (time): void => this.doReportPlay(time), // 报告Emby服务器，播放开始
          doReportProgress: (value: number, playStatus: PlayerStatus): void => this.doReportProgress(value,
            playStatus), // 报告Emby服务器，播放进度
          doReportStop: (time): void => this.doReportStop(time), // 报告Emby服务器，播放结束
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
          doGoBack: () => {
            if (this.navPathStack) {
              this.navPathStack.pop()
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
  private preferencesManager?: PreferencesManager
  private mAutoSubTitle: number = 0 // 自动开启中文字幕
  @State mSubTitleList: MediaStream[] | undefined = undefined // 字幕列表，原始信息, 添加watch，同步到mPlayerSubTitleList
  @LocalStorageLink('subTitleDisplayList') mPlayerSubTitleList: SubTitleInfo[] = [] // 播放器使用的字幕列表，给系统播放器选择字幕使用
  @LocalStorageLink('subTitleIndex') @Watch("watchCurrentSubTitleIndexChange") mCurrentSubTitleIndex: number = -1 // 当前选中的字幕索引，给系统播放器使用
  @LocalStorageLink('subTitleContentList') mSubTitleContentList: SubTitleData[] | undefined = undefined // 单个字幕的内容列表，传递给系统播放器展示使用
  @LocalStorageLink('subTitleLoading') loadingSubTitle: boolean = false
  // 组件相关
  mLoadingDialogId: string = '' // loading dialog id
  // 播放相关
  @State currentVideoParam: VideoPlayerParam = new VideoPlayerParam()
  @State videoType: string = 'Series' // 视频类型，Series, Movie, Single, List
  @State mVideoStreamIndex: number = 0 // 视频流索引，默认0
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

  watchCurrentSubTitleIndexChange() {
    // 找到对应的字幕流数据
    const selectedSubTitleInfo = this.mSubTitleList?.[this.mCurrentSubTitleIndex]
    const mediaSteamIndex = selectedSubTitleInfo?.Index || -1
    this.loadSubTitle(mediaSteamIndex, this.mCurrentEpisodeInfo?.Id || '', this.mPlaybackInfo?.MediaSources?.[this.mVideoStreamIndex].Id || '')
  }

  init() {
    // 自动加载字幕初始化
    if (this.preferencesManager?.has("autoSubTitle")) {
      this.mAutoSubTitle = this.preferencesManager?.get("autoSubTitle", 0) as number
    }
    this.videoType = this.param.videoType || ''
    this.mVideoStreamIndex = this.param.videoStreamIndex || 0 // 视频流索引
    if (this.videoType === 'list') { // 播放列表
      this.mEpisodeList = this.param.items
      this.mCurrentIndex = this.param.currentIndex || 0 // 触发watch
    } else if (this.videoType === 'single') { // 单视频
      this.currentVideoParam = {
        coverUrl: this.param.coverUrl || '',
        mediaUrl: this.param.mediaUrl,
        itemName: this.param.itemName || '',
        subName: this.param.subName,
        itemId: "",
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
      // 如果视频流索引超过了MediaSources的长度，重置为0
      if (this.mVideoStreamIndex >= this.mPlaybackInfo?.MediaSources?.length) {
        this.mVideoStreamIndex = 0
      }
      // 设置当前的字幕列表
      this.mSubTitleList = this.mPlaybackInfo?.MediaSources?.[this.mVideoStreamIndex].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
      this.mPlayerSubTitleList = this.mSubTitleList?.map(ele => {
        return {
          title: ele.DisplayTitle || '',
          subTitle: ele.Title || '',
        } as SubTitleInfo
      });
      const _mediaUrl = this.createMediaUrl(this.mPlaybackInfo, this.mCurrentEpisodeInfo.Id)
      // 如果视频地址存在
      if (_mediaUrl) {
        const _itemName =
          `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
        const _subName = this.mCurrentEpisodeInfo?.Name
        // 拼装视频播放参数
        this.currentVideoParam = {
          coverUrl: this.param.coverUrl || '',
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
    // 设置当前的字幕列表
    this.mSubTitleList = this.mPlaybackInfo?.MediaSources?.[this.mVideoStreamIndex].MediaStreams?.filter(ele => ele.Type === 'Subtitle')
    const _mediaUrl = this.createMediaUrl(this.mPlaybackInfo, movieId)
    // 如果视频地址存在
    if (_mediaUrl) {
      // 拼装视频播放参数
      this.currentVideoParam = {
        coverUrl: this.param.coverUrl || '',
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

  /**
   * 加载字幕
   * @param subTitleIndex
   * @param itemId
   * @param mediaSourcesId
   * @returns
   */
  async loadSubTitle(subTitleIndex: number, itemId: string, mediaSourcesId: string) {
    if (subTitleIndex >= 0 && itemId && mediaSourcesId) {
      const subTitleUrl =
        MediaRequest.getSubTitleUrl(itemId, mediaSourcesId, subTitleIndex,
          'srt')
      this.loadingSubTitle = true
      const response: ResponseResult = await MediaRequest.getSubTitleContent(subTitleUrl)
      this.loadingSubTitle = false
      if (response.errorCode !== 0) {
        UiUtils.toast("获取字幕内容失败")
      }
      const mSubTitleContent = response.data as string
      this.mSubTitleContentList = StringUtil.parseSrt(mSubTitleContent)
    } else {
      UiUtils.toast("无可用字幕")
      throw Error('无可用字幕');
    }
  }

  // 获取播放信息
  async getPlaybackInfo(itemId: string): Promise<PlaybackResponse> {
    const dialogId = UiUtils.showLoadingDialog() as string
    const response: ResponseResult = await MediaRequest.postPlaybackInfo(itemId || '')
    UiUtils.hideLoadingDialog(dialogId)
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
      const firstMediaSource: MediaSource = playbackInfo.MediaSources[this.mVideoStreamIndex]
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
    this.mPlaybackInfo && this.currentVideoParam.itemId &&
    doReportPlay(this.mPlaybackInfo, this.currentVideoParam.itemId, time)
  }

  // 上报播放进度
  doReportProgress(value: number, playStatus: PlayerStatus) {
    this.mPlaybackInfo && this.currentVideoParam.itemId &&
    doReportProgress(this.mPlaybackInfo, this.currentVideoParam.itemId, value, playStatus)
  }

  // 上报播放结束
  doReportStop(time: number) {
    this.mPlaybackInfo && this.currentVideoParam.itemId &&
    doReportStop(this.mPlaybackInfo, this.currentVideoParam.itemId, time)
  }
}
