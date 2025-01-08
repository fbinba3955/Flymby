import { httpRequestPostWithHeaders } from "../../../api/HttpService"
import ResponseResult from "../../../api/ResponseResult"

/**
 * audiobookshelf接口
 */
export class Request {

  static baseUrl:string = 'http://home.881023.top:13378'

  // 登录
  login(username: string, password: string): Promise<ResponseResult> {
    const param: Record<string, Object> = {
      "username": username,
      "password": password,
    }
    const header: Record<string, string> = {
      "Content-Type": "application/json",
    }
    return httpRequestPostWithHeaders(Request.baseUrl + "/login", param, header)
  }
}

