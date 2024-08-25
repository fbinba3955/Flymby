import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpRequestDelete, httpRequestGet, httpRequestPost } from '../HttpService';
import ResponseResult from '../ResponseResult';
import { Common } from '../../api/Common';
import { LatestRequestParam } from '../../viewmodel/request/LatestRequestParam';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';
import { EpisodesRequest } from '../../viewmodel/request/EpisodesRequest';
import { ShowsEpisodesRequest } from '../../viewmodel/request/ShowsEpisodesRequest';
import { NextUpRequest } from '../../viewmodel/request/NextUpRequest';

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
  // 获取剧集集数信息
  static getShowsEpisodes = (params: ShowsEpisodesRequest): Promise<ResponseResult> => {
    const defaultFields =
      'BasicSyncInfo,CanDelete,CanDownload,CommunityRating,OfficialRating,PrimaryImageAspectRatio,ProductionYear'
    const requestParams: Record<string, Object> = {}
    requestParams['UserId'] = params.UserId
    requestParams['SeasonId'] = params.SeasonId
    requestParams['Fields'] = params.Fields || defaultFields
    requestParams['EnableUserData'] = params.EnableUserData
    const requestUrl = `${this.getEmbyShowsEpisodesUrl(params.ItemId)}`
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
  // 获取视频播放地址
  static getPlayUrl = (params: PlayUrlParams): string => {
    const baseUrl = Common.getWholeUrl(Global.currentServerInfo)
    const playUrlPart1 =
      `${baseUrl}${Constants.slash}${Constants.EMBY}/videos/${params.ItemId}/original.${params.Container}?`
    const playUrlPart2 =
      `MediaSourceId=${params.MediaSourceId}&api_key=${params.api_key}&PlaySessionId=${params.PlaySessionId}&DeviceId=${params.DeviceId}`
    return playUrlPart1 + playUrlPart2
  }
}