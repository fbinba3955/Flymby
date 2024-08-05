import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpRequestGet } from '../HttpService';
import ResponseResult from '../ResponseResult';
import { Common } from '../../api/Common';

export class MediaRequest {
  // 获取媒体分类
  static getMediaSort = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl = `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Views`
    return httpRequestGet(requestUrl, {})
  }


  static getLatestRecords = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl = `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Items/Latest`
    return httpRequestGet(requestUrl, requestParams)
  }

  // 获取最近的播放记录
  static getResumes = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl = `${Common.getWholeUrl(Global.currentServerInfo)}${Constants.slash}${Constants.EMBY}/Users/${userId}/Items/Resume`
    return httpRequestGet(requestUrl, requestParams)
  }
}