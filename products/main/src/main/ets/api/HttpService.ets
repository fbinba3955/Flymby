/*
 * @desc：网络请求工具类
 */

import http from '@ohos.net.http';
import ResponseResult from './ResponseResult';
import HttpConfig, { ContentType } from './HttpConfig';
import Constants from '../constants/Constants';
import * as Utils from "../utils/Utils";
import PreferencesUtils from '../utils/PreferencesUtils';
import { Common } from './Common';

PersistentStorage.PersistProp(Constants.Cookie, '');

/**
 * Initiate an HTTP GET request to the specified URL.
 *
 * @param url URL for initiating an HTTP request.
 */
export function httpRequestGet(url: string, params: Record<string, Object>) {
  return httpRequestGetWithHeaders(url, params, Common.createEmbyCommonHeader());
}

export function httpRequestGetWithHeaders(url: string, params: Record<string, Object>,
  headers: Record<string, string>): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  let paramData: Object = params
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.GET,
    extraData: paramData,
    header: headers,
    readTimeout: HttpConfig.HTTP_READ_TIMEOUT,
    connectTimeout: HttpConfig.HTTP_READ_TIMEOUT,
  });
  return doHttpRequest(responseResult)
}

// post请求 使用通用header
export function httpRequestPost(url: string, params: Record<string, Object>): Promise<ResponseResult> {
  return httpRequestPostWithHeaders(url, params, Common.createEmbyCommonHeader());
}

// post请求 带header
export function httpRequestPostWithHeaders(url: string, params: Record<string, Object>,
  headers: Record<string, string>): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  let paramData: Object | null = null
  if ((headers as Record<string, Object>)['content-type'] === ContentType.FORM_URLENCODED) {
    paramData = Object.keys(params)
      .map(key => encodeURIComponent(key) + '=' + encodeURIComponent(params[key].toString()))
      .join('&');
  } else {
    paramData = params
  }
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.POST,
    extraData: paramData,
    header: headers,
    readTimeout: HttpConfig.HTTP_READ_TIMEOUT,
    connectTimeout: HttpConfig.HTTP_READ_TIMEOUT,
  });
  return doHttpRequest(responseResult)
}

// 执行请求
function doHttpRequest(responseResult: Promise<http.HttpResponse>) {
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
