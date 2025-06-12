import { Logger } from '@ohos/common';
import Constants from '../../constants/Constants';
import { GetImageUrlByIdRequestData } from '../../viewmodel/common/GetImageUrlByIdRequestData';
import { ImageType } from '../../viewmodel/enum/ImageEnum';
import { Common } from '../Common';

interface GetImageUrlParams {
  itemId: string,
  maxWidth: number,
  imageType: string
}

export class CommonRequest {
  static createImageUrlParams = (itemId: string, maxWidth: number, imageType: string) => {
    const getImageParams: GetImageUrlByIdRequestData = {
      itemId: itemId,
      imageType: imageType,
      params: {
        "MaxWidth": maxWidth,
      }
    };
    return getImageParams;
  }
  // 获取图片url
  static getImageUrlById = (requestParams: GetImageUrlByIdRequestData): string => {
    let methodPath = `${Constants.EMBY}/Items/${requestParams.itemId}/Images/${requestParams.imageType || ImageType.主要图片}`
    let params = requestParams.params || {}
    if (Object.entries(params).length > 0) {
      methodPath += '?';
      Object.keys(params).forEach(key => {
        methodPath += `&${key}=${params[key]}`;
      });
    }
    Logger.info("getImageUrlById", Common.getBaseUrl() + Constants.slash + methodPath)
    return Common.getBaseUrl() + Constants.slash + methodPath
  }
  // 获取图片url
  static getImageUrl = (params: GetImageUrlParams): string => {
    const _param = this.createImageUrlParams(params.itemId, params.maxWidth, params.imageType);
    return this.getImageUrlById(_param);
  }
}