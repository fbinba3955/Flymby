import { Global } from '../constants/Global'
import { ServerInfoData } from '../viewmodel/ServerInfoData'
import deviceInfo from '@ohos.deviceInfo'
import featureAbility from '@ohos.ability.featureAbility'
import bundleManager from '@ohos.bundle.bundleManager'
import { AuthenticateByNameResponse } from '../viewmodel/response/AuthenticateByNameResponse'
import { AppUtil } from '@pura/harmony-utils'


export class Common {

  static baseUrl: string = 'https://www.wzhi.top'

  static appVersionName: string = AppUtil.getVersionName();

  static embyClient: string = 'Flymby'
  static embyDeviceName: string = deviceInfo.brand
  static embyDeviceId: string = deviceInfo.ODID
  static embyClientVersion: string = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)?.versionName

  // 获取userId
  static getUserId: () => string = () => {
    return Global.currentServerInfo?.user?.Id || Global.currentServerInfo?.loginInfo?.User?.Id ||  ''
  }

  // 获取Emby登录用的token
  static createEmbyLoginHeader: () => Record<string, string> = () => {

    const authorization: string =
      `Emby Client=${Common.embyClient}, Device=${Common.embyDeviceName}, DeviceId=${Common.embyDeviceId}, Version=${Common.embyClientVersion}`

    const embyLoginHeader: Record<string, string> = {
      "accept": 'application/json',
      "content-type": 'application/x-www-form-urlencoded',
      "accept-language": 'zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6',
      "authorization": authorization,
      "User-Agent": "Flymby/" + Common.appVersionName + " (HarmonyOS)",
    }

    return embyLoginHeader;
  }
  // 通用的emby请求header，内部需要包含accessToken
  static createEmbyCommonHeader: () => Record<string, string> = () => {
    const header: Record<string, string> = {}
    header['X-Emby-Client'] = this.embyClient
    header['X-Emby-Device-Name'] = this.embyDeviceName
    header['X-Emby-Device-Id'] = this.embyDeviceId
    header['X-Emby-Client-Version'] = this.embyClientVersion
    header['X-Emby-Token'] = Global.currentServerInfo?.accessToken as string
    header['accept'] = "application/json"
    header["User-Agent"] = "Flymby/" + Common.appVersionName + " (HarmonyOS)"
    return header
  }
  static getBaseUrl: () => string = () => {
    const currentServerInfo: ServerInfoData = Global.currentServerInfo as ServerInfoData
    return Common.getWholeUrl(currentServerInfo)
  }

  static getWholeUrl(serverInfo?: ServerInfoData): string {
    return (serverInfo?.isHttps ? "https" : "http") + "://" + serverInfo?.addr + ":" + serverInfo?.port
  }
}
