/**
 * 服务器列表页面
 */
import NoContentView from '../../../view/NoContentView';
import { ServerInfoData } from '../../../viewmodel/ServerInfoData';
import { Global } from '../../../constants/Global';
import { JSON } from '@kit.ArkTS';
import { TipsDialog } from '@kit.ArkUI';
import { EmbyServerListView } from '../view/EmbyServerListView';
import LoadingDialogView from '../../../view/Dialog/LoadingDialogView';
import Constants from '../../../constants/Constants';
import { PreferencesManager } from '@ohos/common/src/main/ets/utils/PreferencesManager';

@Component
export default struct Servers {
  @Consume('navPathStack') navPathStack: NavPathStack;
  @State title: string | Resource = $r('app.string.media_server')
  serverNameController: TextInputController = new TextInputController()
  @StorageLink(Constants.EMBY_SERVERS) @Watch('saveListInPreferences') embyList: ServerInfoData[] = [] // Emby服务器列表
  @State isConfirmLoading: boolean = false
  @State deletingServerInfo: ServerInfoData | undefined = undefined // 正在处理的服务器信息
  @State deletingType: string | undefined = undefined // 正在删除的服务类型
  private preferencesManager?: PreferencesManager
  private confirmDialog: CustomDialogController = new CustomDialogController({
    builder: TipsDialog({
      title: `确定要删除此服务吗？`,
      primaryButton: {
        value: '删除',
        role: ButtonRole.ERROR,
        action: () => {
          if(this.deletingType === 'emby') {
            // 删除服务器信息
            this.embyList = this.embyList.filter(item => item.remark !== this.deletingServerInfo?.remark)
            // 把服务器列表存入Preference中
            this.preferencesManager?.put("embyList", JSON.stringify(this.embyList))
            this.preferencesManager?.flush()
            if (this.deletingServerInfo?.accessToken === Global.currentServerInfo?.accessToken) {
              Global.currentServerInfo = undefined
              // 把当前使用的ServerInfo存入Preference
              this.preferencesManager?.put(Constants.CURRENT_EMBY, "")
              this.preferencesManager?.flush()
            }
            this.deletingServerInfo = undefined
          }
          this.confirmDialog.close()
        },
      },
      secondaryButton: {
        value: '取消',
        action: () => {
          this.confirmDialog.close()
        }
      },
      onCheckedChange: () => {
        console.info('Callback when the checkbox is clicked')
      }
    }),
  })

  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })

  aboutToAppear(): void {
    this.preferencesManager = new PreferencesManager(getContext())
  }

  aboutToDisappear(): void {

  }

  // 去首页
  gotoHome: () => void = () => {
  }
  // 刷新首页数据
  refreshHome: () => void = () => {
  }

  saveListInPreferences() {
    // 保存embyList到Preferences
    this.preferencesManager?.put("serverList", JSON.stringify(this.embyList))
    this.preferencesManager?.flush()
  }

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontWeight(600)
          .fontSize(18)
          .flexGrow(1)
        SymbolGlyph($r('sys.symbol.plus'))
          .fontSize(16)
          .fontColor([$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .onClick(() => {
            const params: Record<string, Object> = {
            }
            this.navPathStack?.pushPathByName('AddServerHomePage', params)
          })
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_main'))

      Divider()
        .height(1)
      Column() {
        if (this.embyList.length > 0) {
          Text($r('app.string.emby'))
            .label()
          EmbyServerListView({
            serverList: this.embyList,
            onSelectServer: (serverInfo: ServerInfoData) => {
              // 存储当前登录的服务器信息
              Global.currentServerInfo = serverInfo
              // 把当前使用的ServerInfo存入Preference
              this.preferencesManager?.put(Constants.CURRENT_EMBY, JSON.stringify(serverInfo))
              this.preferencesManager?.flush()
              this.gotoHome()
            },
            onDeleteServer: (serverInfo: ServerInfoData) => {
              this.deletingType = 'emby'
              this.deletingServerInfo = serverInfo
              this.confirmDialog.open()
            }
          }) {}
        }
        if (this.embyList.length === 0) {
          NoContentView({
            content: $r('app.string.no_media_sever'),
          })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .width("100%")
      .flexGrow(1)
    }
    .width("100%")
    .height("100%")
    .flexGrow(1)
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}

@Extend(Text)
function label() {
  .fontSize('14fp')
  .fontWeight(FontWeight.Bold)
  .margin({left: 10, right: 10, top: 15, bottom: 5})
}
