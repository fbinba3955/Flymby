import Constants from '../../constants/Constants'
import { Common } from '../Common'
import { httpRequestPostWithHeaders } from '../HttpService'
import ResponseResult from '../ResponseResult'

interface LoginParams {
  baseUrl: string,
  userName: string,
  password?: string,
}

export class LoginRequest {

  // 登录操作
  static login =
    (loginParams: LoginParams): Promise<ResponseResult> => {
      const requestUrl = loginParams?.baseUrl + Constants.slash + Constants.EMBY + "/Users/AuthenticateByName";
      const headers: Record<string, string> = Common.createEmbyLoginHeader();
      const params:Record<string, Object> = {}
      params['Username'] = loginParams.userName
      params['Pw'] = loginParams.password as string
      return httpRequestPostWithHeaders(requestUrl, params, headers);
    }
}