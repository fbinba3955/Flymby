import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpRequestGet } from '../HttpService';
import ResponseResult from '../ResponseResult';
import { Common } from '../../api/Common';
import { LatestRequestParam } from '../../viewmodel/request/LatestRequestParam';
import { CommonRequest } from './CommonRequest';
import { MediaSource } from '../../viewmodel/media/PlaybackResponse';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';

export class MediaRequest {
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
  // 获取视频播放地址
  static getPlayUrl = (params: PlayUrlParams): string => {
    const baseUrl = Common.getWholeUrl(Global.currentServerInfo)
    const playUrlPart1 =
      `${baseUrl}${Constants.slash}${Constants.EMBY}/videos/${params.ItemId}/original.${params.Container}?`;
    const playUrlPart2 = `MediaSourceId=${params.MediaSourceId}&api_key=${params.api_key}&PlaySessionId=${params.PlaySessionId}&DeviceId=${params.DeviceId}`
    return playUrlPart1 + playUrlPart2
  }
}