/*
 * @desc：网络请求工具类
 */

import http from '@ohos.net.http';
import ResponseResult from './ResponseResult';
import HttpConfig, { ContentType } from './HttpConfig';
import Constants from '../constants/Constants';
import * as Utils from "../utils/Utils";
import PreferencesUtils from '../utils/PreferencesUtils';

PersistentStorage.PersistProp(Constants.Cookie, '');

/**
 * Initiate an HTTP GET request to the specified URL.
 *
 * @param url URL for initiating an HTTP request.
 */
export function httpRequestGet(url: string) {
  return httpRequest(url, http.RequestMethod.GET);
}

/**
 * Initiate an HTTP POST request to the specified URL.
 *
 * @param url URL for initiating an HTTP request
 * @param newsData Additional data of the request
 * @returns
 */
export function httpRequestPost(url: string, params: Object) {
  return httpRequest(url, http.RequestMethod.POST, params);
}


export function httpRequestPostWithHeaders(url: string, params: Record<string, Object>, headers: Object) {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  const urlEncodedData = Object.keys(params)
    .map(key => encodeURIComponent(key) + '=' + encodeURIComponent(params[key].toString()))
    .join('&');
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.POST,
    extraData: urlEncodedData,
    header: headers,
    readTimeout: HttpConfig.HTTP_READ_TIMEOUT,
    connectTimeout: HttpConfig.HTTP_READ_TIMEOUT,
  });
  let serverData = new ResponseResult();
  return responseResult.then((value: http.HttpResponse) => {
    if (value.responseCode === HttpConfig.HTTP_CODE_200) {
      let result = `${value.result}`;
      serverData = JSON.parse(result);
      let resultJson: ResponseResult = new ResponseResult();
      let resultData: Object = JSON.parse(result);
      if (resultJson.errorCode === HttpConfig.SERVER_CODE_SUCCESS) {
        serverData.data = resultData;
      }
      serverData.errorCode = resultJson.errorCode;
      serverData.errorMsg = resultJson.errorMsg;
    } else {
      serverData.errorMsg = `${$r('app.string.http_error_message')}&${value.responseCode}`;
    }
    return serverData;
  }).catch(() => {
    serverData.errorMsg = $r('app.string.http_error_message');
    return serverData;
  });
}

function httpRequest(url: string, method: http.RequestMethod, params?: object): Promise<ResponseResult> {

  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {
    //header['set-cookie'] = cookie;
    //header['Cookie'] = PreferencesUtils.getStringData(Constants.Cookie)
    //console.info('header: ' + JSON.stringify(header));
  });

  let responseResult = httpRequest.request(url, {
    method: method,
    extraData: params,
    header: {
      'Content-Type': ContentType.JSON,
    },
    readTimeout: HttpConfig.HTTP_READ_TIMEOUT,
    connectTimeout: HttpConfig.HTTP_READ_TIMEOUT,
  });
  let serverData = new ResponseResult();

  // Processes the data and returns.
  return responseResult.then((value: http.HttpResponse) => {
    if (value.responseCode === HttpConfig.HTTP_CODE_200) {
      // Obtains the returned data.
      let result = `${value.result}`;
      if (url.includes("login") && !Utils.isEmpty(value.header['set-cookie']) ||
        url.includes("register") && !Utils.isEmpty(value.header['set-cookie'])) {
        AppStorage.Set(Constants.Cookie,
          `loginUserName_wanandroid_com=${params ? ['username'] : ''};` + value.header['set-cookie'])
        //AppStorage.SetOrCreate('Cookie', `loginUserName_wanandroid_com=${params['username']};` + value.header['set-cookie'])
        //PersistentStorage.PersistProp('Cookie', `loginUserName_wanandroid_com=${params['username']};`+value.header['set-cookie']);
        //PreferencesUtils.putStringData(Constants.Cookie, `loginUserName_wanandroid_com=${params['username']};`+value.header['set-cookie'])
      }
      let resultJson: ResponseResult = JSON.parse(result);
      if (resultJson.errorCode === HttpConfig.SERVER_CODE_SUCCESS) {
        serverData.data = resultJson.data;
      }
      serverData.errorCode = resultJson.errorCode;
      serverData.errorMsg = resultJson.errorMsg;
    } else {
      serverData.errorMsg = `${$r('app.string.http_error_message')}&${value.responseCode}`;
    }
    return serverData;
  }).catch(() => {
    serverData.errorMsg = $r('app.string.http_error_message');
    return serverData;
  });
}
