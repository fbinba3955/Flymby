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
export function httpRequestGet(url: string, params?: Record<string, Object>) {
  if (params) {
    return httpRequestGetWithHeaders(url, params, Common.createEmbyCommonHeader());
  } else {
    return httpRequestGetWithHeaders(url, Object({}), Common.createEmbyCommonHeader());
  }
}

export function httpRequestGetStream(url: string, params?: Record<string, Object>) {
  if (params) {
    return httpRequestGetStreamWithHeaders(url, params, Common.createEmbyCommonHeader());
  } else {
    return httpRequestGetStreamWithHeaders(url, Object({}), Common.createEmbyCommonHeader());
  }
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
    readTimeout: 60000,
    connectTimeout: 10000,
  });
  return doHttpRequest(responseResult)
}

export function httpRequestGetStreamWithHeaders(url: string, params: Record<string, Object>,
  headers: Record<string, string>): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  let paramData: Object = params
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.GET,
    extraData: paramData,
    header: headers,
    readTimeout: 60000,
    connectTimeout: 10000,
  });
  return doHttpRequestStream(responseResult)
}

// post请求 使用通用header
export function httpRequestPost(url: string, params?: Record<string, Object>): Promise<ResponseResult> {
  return httpRequestPostWithHeaders(url, params, Common.createEmbyCommonHeader());
}

// delete请求 使用通用header
export function httpRequestDelete(url: string, params?: Record<string, Object>): Promise<ResponseResult> {
  return httpRequestDeleteWithHeaders(url, params, Common.createEmbyCommonHeader());
}

// post请求 带header
export function httpRequestPostWithHeaders(url: string, params?: Record<string, Object>,
  headers?: Record<string, string>): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  let paramData: Object | undefined = undefined
  if (params) {
    if ((headers as Record<string, Object>)['content-type'] === ContentType.FORM_URLENCODED) {
      paramData = Object.keys(params)
        .map(key => encodeURIComponent(key) + '=' + encodeURIComponent(params[key].toString()))
        .join('&');
    } else {
      paramData = params
    }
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

// 发送POST请求
export function httpEmbyPost(url: string, bodyParam: object): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  const headers = Common.createEmbyCommonHeader()
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.POST,
    extraData: bodyParam,
    header: headers,
    readTimeout: HttpConfig.HTTP_READ_TIMEOUT,
    connectTimeout: HttpConfig.HTTP_READ_TIMEOUT,
  });
  return doHttpRequest(responseResult)
}

// DELETE请求 带header
export function httpRequestDeleteWithHeaders(url: string, params?: Record<string, Object>,
  headers?: Record<string, string>): Promise<ResponseResult> {
  let httpRequest = http.createHttp();
  httpRequest.on('headersReceive', (header) => {

  });
  let paramData: Object | undefined = undefined
  if (params) {
    if ((headers as Record<string, Object>)['content-type'] === ContentType.FORM_URLENCODED) {
      paramData = Object.keys(params)
        .map(key => encodeURIComponent(key) + '=' + encodeURIComponent(params[key].toString()))
        .join('&');
    } else {
      paramData = params
    }
  }
  let responseResult = httpRequest.request(url, {
    method: http.RequestMethod.DELETE,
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
    if (value.responseCode === HttpConfig.HTTP_CODE_200 || value.responseCode === 204) {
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
      serverData.errorCode = value.responseCode;
      serverData.errorMsg = `${getContext().resourceManager.getStringSync($r('app.string.http_error_message'))} 错误代码：${value.responseCode}`;
    }
    return serverData;
  }).catch(() => {
    serverData.errorMsg = getContext().resourceManager.getStringSync($r('app.string.http_error_message'));
    return serverData;
  });
}

// 执行请求，返回原始数据内容
function doHttpRequestStream(responseResult: Promise<http.HttpResponse>) {
  let serverData = new ResponseResult();
  return responseResult.then((value: http.HttpResponse) => {
    if (value.responseCode === HttpConfig.HTTP_CODE_200) {
      let result = `${value.result}`;
      serverData.data = result;
      serverData.errorCode = 0;
      serverData.errorMsg = 'success';
    } else {
      serverData.errorCode = value.responseCode;
      serverData.errorMsg = `${$r('app.string.http_error_message')}&${value.responseCode}`;
    }
    return serverData;
  }).catch(() => {
    serverData.errorMsg = $r('app.string.http_error_message');
    return serverData;
  });
}
