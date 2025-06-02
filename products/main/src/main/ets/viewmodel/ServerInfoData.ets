/**
 * 服务器信息
 */
import { AuthenticateByNameResponse, User } from './response/AuthenticateByNameResponse'

export class ServerInfoData {
  mediaFlag?: string | Resource = 'emby'
  remark?: string | Resource = ''
  addr?: string | Resource = ''
  port?: string | Resource = ''
  username?: string | Resource = ''
  password?: string | Resource = ''
  isHttps?: boolean = false
  loginInfo?: AuthenticateByNameResponse
  user? : User
  accessToken?: string

  constructor(mediaFlag: string | Resource, remark: string | Resource, addr: string | Resource, port: string | Resource,
    username: string | Resource, password: string | Resource, isHttps: boolean) {
    this.mediaFlag = mediaFlag
    this.remark = remark
    this.addr = addr
    this.port = port
    this.username = username
    this.password = password
    this.isHttps = isHttps
  }

}
