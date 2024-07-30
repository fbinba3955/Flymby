interface EmbyLoginHeader {
  "accept": string,
  "content-type": string,
  "accept-language": string,
  "authorization": string,
}


export class Common {
  // emby的token
  static embyAccessToken: string = ''
  static embyClient: string = 'huawei'
  static embyDeviceName: string = 'phone'
  static embyDeviceId: string = '395395'
  static embyClientVersion: string = '1.0.0'
  // 获取Emby登录用的token
  static createEmbyLoginHeader: () => Object = () => {

    const authorization: string =
      `Emby Client=${Common.embyClient}, Device=${Common.embyDeviceName}, DeviceId=${Common.embyDeviceId}, Version=${Common.embyClientVersion}`

    const embyLoginHeader: EmbyLoginHeader = {
      "accept": 'application/json',
      "content-type": 'application/x-www-form-urlencoded',
      "accept-language": 'zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6',
      "authorization": authorization,
    }

    return embyLoginHeader;
  }
}