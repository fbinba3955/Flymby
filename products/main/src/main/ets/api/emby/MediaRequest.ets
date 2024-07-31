import Constants from '../../constants/Constants';
import { Global } from '../../constants/Global';
import { httpRequestGet } from '../HttpService';
import ResponseResult from '../ResponseResult';

export class MediaRequest {
  // 获取媒体分类
  static getMediaSort = (requestParams: Record<string, Object> = {}): Promise<ResponseResult> => {
    const userId = requestParams['userId']
    const requestUrl = `${Global.currentServerInfo.wholeUrl()}${Constants.slash}${Constants.EMBY}/Users/${userId}/Views`
    return httpRequestGet(requestUrl, {})
  }
}