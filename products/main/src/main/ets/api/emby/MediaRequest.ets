import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpRequestGet } from '../HttpService';
import ResponseResult from '../ResponseResult';
import { Common } from '../../api/Common';

export class MediaRequest {
  // 获取媒体分类
  static getMediaSort = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Views`
    return httpRequestGet(requestUrl, {})
  }
  static getLatestRecords = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl =
      `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Items/Latest`
    return httpRequestGet(requestUrl, requestParams)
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
  static getPlayUrl = (source: string | Object): string => {
    const baseUrl = Common.getWholeUrl(Global.currentServerInfo)
    if (typeof source === 'string') {
      if (source.startsWith('http')) {
        return source;
      } else {
        return baseUrl + Constants.slash + Constants.EMBY + source
      }
    } else if (typeof source === 'object') {
      const sourceRecord: Record<string, Object> = source as Record<string, Object>
      if (sourceRecord['Container'] as string === 'strm') {
        return sourceRecord['Path'] as string
      } else {
        const streamPath = sourceRecord["DirectStreamUrl"] ?? sourceRecord['Path'];
        if ((streamPath as string)?.startsWith('http')) {
          return streamPath as string;
        } else {
          // return getFinalUrl(embyPoint + streamPath);
          const playSteamUrl =
            `${baseUrl}${Constants.slash}${Constants.EMBY}/videos/${sourceRecord["ItemId"]}/stream.${sourceRecord["Container"]}?MediaSourceId=${sourceRecord["Id"]}`;
          return playSteamUrl
        }
      }
    } else {
      return source
    }
  }
}