import { httpRequestGetWithHeaders, httpRequestPostWithHeaders } from "../../../api/HttpService"
import ResponseResult from "../../../api/ResponseResult"
import { AbsCommon } from "../AbsCommon"

const header: Record<string, string> = {
  "Content-Type": "application/json",
}

const API: string = '/api'

const loginApi = "/login"

const getAllLibrariesApi = API + "/libraries"

/**
 * audio book shelf接口
 */
export class AbsRequest {

  static baseUrl:string = ''

  // 是否已经初始化成功
  static initFinish() {
    return !!AbsRequest.baseUrl
  }

  // 是否已经登录
  static loginFinish() {
    return !!AbsCommon.absToken
  }

  // 获取封面url
  static createCoverUrl(id: string): string {
    // http://{domain}/api/items/18ea7ea2-fc47-4207-b547-2ebb28e16b46/cover
    return AbsRequest.baseUrl + API + '/items/' + id + '/cover'
  }

  static createAudioUrl(id: string, ino: string): string {
    // http://{domain}/api/items/18ea7ea2-fc47-4207-b547-2ebb28e16b46/audio
    return AbsRequest.baseUrl + API + '/items/' + id + '/file/' + ino + '?token=' + AbsCommon.absToken
  }

  // 创建通用的失败promise
  createFailPromise(code: number, msg: string): Promise<ResponseResult> {
    return new Promise((resolve, reject) => {
      const failResult = new ResponseResult()
      failResult.errorCode = code
      failResult.errorMsg = msg
      resolve(failResult)
    })
  }

  // 创建通用的header
  createCommonHeader(): Record<string, string> {
    const header: Record<string, string> = {}
    header['Content-Type'] = 'application/json'
    header['Authorization'] = "Bearer " + AbsCommon.absToken
    return header
  }

  // 登录
  login(username: string, password: string): Promise<ResponseResult> {
    if (AbsRequest.initFinish() === false) {
      return this.createFailPromise(-1009, 'baseUrl is not init')
    }
    const param: Record<string, Object> = {
      "username": username,
      "password": password,
    }
    return httpRequestPostWithHeaders(AbsRequest.baseUrl + loginApi, param, header)
  }

  // 获取所有的library
  getAllLibraries(): Promise<ResponseResult> {
    if (AbsRequest.loginFinish() === false) {
      return this.createFailPromise(-1008, 'not login')
    }
    return httpRequestGetWithHeaders(AbsRequest.baseUrl + getAllLibrariesApi, {}, this.createCommonHeader())
  }

  // Get a Library's Items
  // 获取一个library的items
  getLibraryItems(libraryId: string): Promise<ResponseResult> {
    if (AbsRequest.loginFinish() === false) {
      return this.createFailPromise(-1008, 'not login')
    }
    return httpRequestGetWithHeaders(AbsRequest.baseUrl + API + '/libraries/' + libraryId + '/items', {}, this.createCommonHeader())
  }

  // 获取一个item的详细信息
  getItem(id: string): Promise<ResponseResult> {
    if (AbsRequest.loginFinish() === false) {
      return this.createFailPromise(-1008, 'not login')
    }
    return httpRequestGetWithHeaders(AbsRequest.baseUrl + API + '/items/' + id, {}, this.createCommonHeader())
  }
}

