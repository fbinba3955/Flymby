import { ServerInfoData } from '../viewmodel/ServerInfoData'

export class Global {

  static currentServerInfo: ServerInfoData | undefined // 当前使用的服务器信息

  static loadingDialogId: string = '' // loading dialog id
}
