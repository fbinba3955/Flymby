import { httpRequestGetWithHeaders, httpRequestPostWithHeaders } from "../../../api/HttpService"
import ResponseResult from "../../../api/ResponseResult"
import { Common } from "../Common"

const header: Record<string, string> = {
  "Content-Type": "application/json",
}

const API: string = '/api'

const loginApi = "/login"

const getAllLibrariesApi = API + "/libraries"

/**
 * audio book shelf接口
 */
export class Request {

  static baseUrl:string = 'http://home.881023.top:13378'

  // 是否已经初始化成功
  static initFinish() {
    return !!Request.baseUrl
  }

  // 是否已经登录
  static loginFinish() {
    return !!Common.absToken
  }

  // 创建通用的失败promise
  createFailPromise(code: number, msg: string): Promise<ResponseResult> {
    return new Promise((resolve, reject) => {
      const failResult = new ResponseResult()
      failResult.errorCode = code
      failResult.errorMsg = msg
      reject(failResult)
    })
  }

  // 创建通用的header
  createCommonHeader(): Record<string, string> {
    const header: Record<string, string> = {}
    header['Content-Type'] = 'application/json'
    header['Authorization'] = "Bearer " + Common.absToken
    return header
  }

  // 登录
  login(username: string, password: string): Promise<ResponseResult> {
    if (Request.initFinish() === false) {
      return this.createFailPromise(-1009, 'baseUrl is not init')
    }
    const param: Record<string, Object> = {
      "username": username,
      "password": password,
    }
    return httpRequestPostWithHeaders(Request.baseUrl + loginApi, param, header)
  }

  // 获取所有的library
  getAllLibraries(): Promise<ResponseResult> {
    if (Request.loginFinish() === false) {
      return this.createFailPromise(-1008, 'not login')
    }
    return httpRequestGetWithHeaders(Request.baseUrl + getAllLibrariesApi, {}, this.createCommonHeader())
  }

}

