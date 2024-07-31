import Constants from '../../constants/Constants';
import { GetImageUrlByIdRequestData } from '../../viewmodel/common/GetImageUrlByIdRequestData';
import { Common } from '../Common';

export class CommonRequest {
  // 获取图片url
  static getImageUrlById =
    (requestParams: GetImageUrlByIdRequestData): string => {
      let methodPath = `${Constants.EMBY}/Items/${requestParams.itemId}/Images/${requestParams.imageType}`
      let params = requestParams.params
      if (Object.entries(params).length > 0) {
        methodPath += '?';
        Object.keys(params).forEach(key => {
          methodPath += `&${key}=${params[key]}`;
        });
      }
      return Common.getBaseUrl + Constants.slash + methodPath
    }
}