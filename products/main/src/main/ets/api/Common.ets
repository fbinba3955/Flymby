import { Global } from '../constants/Global'
import { ServerInfoData } from '../viewmodel/ServerInfoData'


export class Common {
  // emby的token
  static embyAccessToken: string = '' // 全局唯一，定义为当前正在使用的emby服务器
  static embyClient: string = 'huawei'
  static embyDeviceName: string = 'phone'
  static embyDeviceId: string = '395395'
  static embyClientVersion: string = '1.0.0'
  // 获取Emby登录用的token
  static createEmbyLoginHeader: () => Record<string, Object> = () => {

    const authorization: string =
      `Emby Client=${Common.embyClient}, Device=${Common.embyDeviceName}, DeviceId=${Common.embyDeviceId}, Version=${Common.embyClientVersion}`

    const embyLoginHeader: Record<string, Object> = {
      "accept": 'application/json',
      "content-type": 'application/x-www-form-urlencoded',
      "accept-language": 'zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6',
      "authorization": authorization,
    }

    return embyLoginHeader;
  }
  // 通用的emby请求header，内部需要包含accessToken
  static createEmbyCommonHeader: () => Record<string, Object> = () => {
    const header: Record<string, Object> = {}
    header['X-Emby-Client'] = this.embyClient
    header['X-Emby-Device-Name'] = this.embyDeviceName
    header['X-Emby-Device-Id'] = this.embyDeviceId
    header['X-Emby-Client-Version'] = this.embyClientVersion
    header['X-Emby-Token'] = this.embyAccessToken
    header['accept'] = "application/json"
    return header
  }
  static getBaseUrl: () => string = () => {
    const currentServerInfo: ServerInfoData = Global.currentServerInfo as ServerInfoData
    return Common.getWholeUrl(currentServerInfo)
  }

  static getWholeUrl(serverInfo: ServerInfoData): string {
    return (serverInfo.isHttps ? "https" : "http") + "://" + serverInfo.addr + ":" + serverInfo.port
  }
}