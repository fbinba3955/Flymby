import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpEmbyPost, httpRequestDelete, httpRequestGet, httpRequestGetStream, httpRequestPost } from '../HttpService';
import ResponseResult from '../ResponseResult';
import { Common } from '../../api/Common';
import { LatestRequestParam } from '../../viewmodel/request/LatestRequestParam';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';
import { EpisodesRequest } from '../../viewmodel/request/EpisodesRequest';
import { ShowsEpisodesRequest } from '../../viewmodel/request/ShowsEpisodesRequest';
import { NextUpRequest } from '../../viewmodel/request/NextUpRequest';
import { ReportProgressRequest } from '../../viewmodel/request/ReportProgressRequest';
import { ReportPlayingRequest } from '../../viewmodel/request/ReportPlayingRequest';
import { ReportStopRequest } from '../../viewmodel/request/ReportStopRequest';
import { GenresRequest } from '../../viewmodel/request/GenresRequest';
import { PlaybackInfoUrlParam } from '../../viewmodel/request/PlaybackInfoUrlParam';
import { createPlaybackCommonBodyParam } from './util/RequestUtil';

export class MediaRequest {
  // 获取Emby基础地址
  static getEmbyBaseUrl = () => {
    return `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}`
  }
  // 获取Emby User Items 地址
  static getEmbyUserItemUrl = (userId: string) => {
    return `${this.getEmbyBaseUrl()}/Users/${userId}/Items`
  }
  // 获取剧集集数信息地址
  static getEmbyShowsEpisodesUrl = (itemId: string) => {
    return `${this.getEmbyBaseUrl()}/Shows/${itemId}/Episodes`
  }
  // 获取字幕地址
  static getSubTitleUrl = (itemId: string, mediaSourceId: string, index: number, format: string = 'srt') => {
    return `${this.getEmbyBaseUrl()}/Videos/${itemId}/${mediaSourceId}/Subtitles/${index}/Stream.${format}`
  }
  // 获取视频播放地址
  static getPlayUrl = (params: PlayUrlParams): string => {
    const baseUrl = Common.getWholeUrl(Global.currentServerInfo)
    const playUrlPart1 =
      `${baseUrl}${Constants.slash}${Constants.EMBY}/videos/${params.ItemId}/original.${params.Container}?`
    const playUrlPart2 =
      `MediaSourceId=${params.MediaSourceId}&api_key=${params.api_key}&PlaySessionId=${params.PlaySessionId}&DeviceId=${params.DeviceId}`
    return playUrlPart1 + playUrlPart2
  }
  // 获取媒体分类
  static getMediaSort = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Views`
    return httpRequestGet(requestUrl, {})
  }
  // 获取某一媒体分类下的最近更新
  // ParentId 分类
  // Limit 数量限制
  static getLatestRecords = (requestParams: LatestRequestParam, userId: string): Promise<ResponseResult> => {
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Items/Latest`
    return httpRequestGet(requestUrl, requestParams as Record<string, Object>)
  }
  // 获取最近的播放记录
  static getResumes = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Items/Resume`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 播放信息获取
  static getPlaybackInfo = (id: string): Promise<ResponseResult> => {
    const requestParams: Record<string, Object> = {}
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Items/${id}/PlaybackInfo`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 用POST方式获取播放信息
  static postPlaybackInfo = (id: string): Promise<ResponseResult> => {
    const urlParam = new PlaybackInfoUrlParam()
    urlParam.UserId = Common.getUserId()
    // 根据urlParam拼装url
    let requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Items/${id}/PlaybackInfo`
    requestUrl = `${requestUrl}?UserId=${urlParam.UserId}&IsPlayback=${urlParam.IsPlayback}&AutoOpenLiveStream=${urlParam.AutoOpenLiveStream}&StartTimeTicks=${urlParam.StartTimeTicks}&MaxStreamingBitrate=${urlParam.MaxStreamingBitrate}`
    return httpEmbyPost(requestUrl, createPlaybackCommonBodyParam())
  }
  // 获取剧集集数信息
  static getShowsEpisodes = (params: ShowsEpisodesRequest): Promise<ResponseResult> => {
    const defaultFields =
      'BasicSyncInfo,CanDelete,CanDownload,CommunityRating,OfficialRating,PrimaryImageAspectRatio,ProductionYear'
    const requestParams: Record<string, Object> = {}
    requestParams['UserId'] = params.UserId
    requestParams['SeasonId'] = params.SeasonId
    requestParams['Fields'] = params.Fields || defaultFields
    requestParams['EnableUserData'] = params.EnableUserData
    const requestUrl = `${this.getEmbyShowsEpisodesUrl(params.SeasonId)}`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 获取剧集详细信息
  static getEpisodeDetail = (params: EpisodesRequest): Promise<ResponseResult> => {
    const requestParams: Record<string, Object> = {}
    const requestUrl = `${this.getEmbyUserItemUrl(params.userId)}/${params.itemId}`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 查询当前媒体查询nextUp
  static getNextUp = (params: NextUpRequest): Promise<ResponseResult> => {
    const defaultFields =
      'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,OfficialRating'
    const requestUrl = `${this.getEmbyBaseUrl()}/Shows/NextUp`
    const requestParams: Record<string, Object> = {}
    requestParams['SeriesId'] = params.SeriesId
    requestParams['Fields'] = params.Fields || defaultFields
    requestParams['EnableTotalRecordCount'] = params.EnableTotalRecordCount
    requestParams['Limit'] = params.Limit
    requestParams['EnableUserData'] = params.EnableUserData
    return httpRequestGet(requestUrl, requestParams)
  }
  // 获取季相关信息
  static getSeasons = (itemId: string): Promise<ResponseResult> => {
    const params: Record<string, string> = {}
    params['userId'] = Common.getUserId()
    params['EnableImages'] = 'true'
    params['Fields'] =
      'BasicSyncInfo,CanDelete,CanDownload,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,OfficialRating'
    params['EnableTotalRecordCount'] = 'false'
    const requestUrl = `${this.getEmbyBaseUrl()}/Shows/${itemId}/Seasons`
    return httpRequestGet(requestUrl, params)
  }
  // 修改某个项目的已播放状态
  static changeItemPlayed = (played: boolean, userId: string, itemId: string): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Users/${userId}/PlayedItems/${itemId}`
    if (played) {
      return httpRequestPost(requestUrl, undefined)
    } else {
      return httpRequestDelete(requestUrl, undefined)
    }
  }
  // 修改某个项目的收藏状态
  static changeItemFavorite = (favorite: boolean, userId: string, itemId: string): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Users/${userId}/FavoriteItems/${itemId}`
    if (favorite) {
      return httpRequestPost(requestUrl, undefined)
    } else {
      return httpRequestDelete(requestUrl, undefined)
    }
  }
  // 更新影片播放进度
  // Reports playback progress within a session
  static reportProgress = (params: ReportProgressRequest): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Sessions/Playing/Progress`
    const requestParams: Record<string, Object> = {}
    requestParams['VolumeLevel'] = params.VolumeLevel || 100
    requestParams['IsMuted'] = params.IsMuted || false
    requestParams['IsPaused'] = params.IsPaused || false
    requestParams['RepeatMode'] = params.RepeatMode || 'RepeatNone'
    requestParams['PositionTicks'] = params.PositionTicks || 0
    requestParams['SubtitleStreamIndex'] = params.SubtitleStreamIndex || 0
    requestParams['AudioStreamIndex'] = params.AudioStreamIndex || 0
    requestParams['PlayMethod'] = params.PlayMethod || 'DirectStream'
    requestParams['PlaySessionId'] = params.PlaySessionId || ''
    requestParams['MediaSourceId'] = params.MediaSourceId || ''
    requestParams['CanSeek'] = params.CanSeek || true
    requestParams['ItemId'] = params.ItemId || ''
    return httpRequestPost(requestUrl, requestParams)
  }
  // 报告播放开始
  // Reports playback has started within a session
  static reportPlaybackStart = (params: ReportPlayingRequest): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Sessions/Playing`
    const requestParams: Record<string, Object> = {}
    requestParams['VolumeLevel'] = params.VolumeLevel || 100
    requestParams['NowPlayingQueue'] = params.NowPlayingQueue || []
    requestParams['IsMuted'] = params.IsMuted || false
    requestParams['IsPaused'] = params.IsPaused || false
    requestParams['RepeatMode'] = params.RepeatMode || 'RepeatNone'
    requestParams['PlaybackStartTimeTicks'] = params.PlaybackStartTimeTicks || 0
    requestParams['PositionTicks'] = params.PositionTicks || 0
    requestParams['SubtitleStreamIndex'] = params.SubtitleStreamIndex || 0
    requestParams['AudioStreamIndex'] = params.AudioStreamIndex || 0
    requestParams['PlayMethod'] = params.PlayMethod || 'DirectStream'
    requestParams['PlaySessionId'] = params.PlaySessionId || ''
    requestParams['MediaSourceId'] = params.MediaSourceId || ''
    requestParams['CanSeek'] = params.CanSeek || true
    requestParams['ItemId'] = params.ItemId || ''
    return httpRequestPost(requestUrl, requestParams)
  }
  // 查找某一媒体库下面的所有的Genres
  static getGenres = (params: GenresRequest): Promise<ResponseResult> => {
    const requestParams: Record<string, Object> = {}
    requestParams['SortBy'] = params.SortBy || 'SortName'
    requestParams['SortOrder'] = params.SortOrder || 'Ascending'
    requestParams['ParentId'] = params.ParentId || ''
    requestParams['Limit'] = params.Limit || 30
    requestParams['Recursive'] = params.Recursive || true
    requestParams['userId'] = params.userId || Common.getUserId()
    requestParams['IncludeItemTypes'] = params.IncludeItemTypes || 'Movie,Series'
    requestParams['Fields'] = params.Fields ||
      'BasicSyncInfo,CanDelete,Container,PrimaryImageAspectRatio,ProductionYear,CommunityRating,OfficialRating,Prefix'
    requestParams['StartIndex'] = params.StartIndex || 0
    requestParams['EnableImageTypes'] = params.EnableImageTypes || 'Primary,Backdrop,Thumb'
    requestParams['ImageTypeLimit'] = params.ImageTypeLimit || '1'
    const requestUrl = `${this.getEmbyBaseUrl()}/Genres`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 报告播放结束
  // Reports playback has stopped within a session
  static reportPlaybackStopped = (params: ReportStopRequest): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Sessions/Playing/Stopped`
    const requestParams: Record<string, Object> = {}
    requestParams['NowPlayingQueue'] = params.NowPlayingQueue || []
    requestParams['PositionTicks'] = params.PositionTicks || 0
    requestParams['PlaySessionId'] = params.PlaySessionId || ''
    requestParams['MediaSourceId'] = params.MediaSourceId || ''
    requestParams['ItemId'] = params.ItemId || ''
    return httpRequestPost(requestUrl, requestParams)
  }
  // 获取item,带参数
  static getItemsByOption = (requestParams: Record<string, string>): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Users/${Common.getUserId()}/Items`
    return httpRequestGet(requestUrl, requestParams)
  }
  // 获取item
  static getOneUserItem = (itemId: string): Promise<ResponseResult> => {
    const requestUrl = `${this.getEmbyBaseUrl()}/Users/${Common.getUserId()}/Items/${itemId}`
    return httpRequestGet(requestUrl, {})
  }
  // 获取字幕内容
  static getSubTitleContent = (url: string): Promise<ResponseResult> => {
    return httpRequestGetStream(url, {})
  }
}