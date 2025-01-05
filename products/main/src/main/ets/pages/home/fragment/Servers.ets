/**
 * 服务器列表页面
 */
import InputGroup from '../../../view/InputGroup';
import NoContentView from '../../../view/NoContentView';
import { ServerInfoData } from '../../../viewmodel/ServerInfoData';
import StringUtil from '../../../utils/StringUtil';
import { LoginRequest } from '../../../api/emby/LoginRequest';
import ResponseResult from '../../../api/ResponseResult';
import UiUtils from '../../../utils/UiUtil';
import { Global } from '../../../constants/Global';
import { Common } from '../../../api/Common';
import { PreferencesManager } from '../../../utils/PreferencesManager';
import { JSON } from '@kit.ArkTS';
import { AuthenticateByNameResponse } from '../../../viewmodel/response/AuthenticateByNameResponse';
import { TipsDialog } from '@kit.ArkUI';

@Component
export default struct Servers {
  @State title: string | Resource = $r('app.string.media_server')
  @State showAdd: boolean = false
  serverNameController: TextInputController = new TextInputController()
  @State serverName: string | Resource = ''
  @State serverAddr: string | Resource = ''
  @State serverPort: string | Resource = '8096'
  @State serverUserName: string | Resource = ''
  @State serverPassword: string | Resource = ''
  @State isHttps: boolean = false
  @State serverList: ServerInfoData[] = []
  @State isConfirmLoading: boolean = false
  @State deletingServerInfo: ServerInfoData | undefined = undefined // 正在处理的服务器信息
  private preferencesManager?: PreferencesManager
  private confirmDialog: CustomDialogController = new CustomDialogController({
    builder: TipsDialog({
      title: '确定要删除此服务器信息吗？',
      primaryButton: {
        value: '删除',
        role: ButtonRole.ERROR,
        action: () => {
          // 删除服务器信息
          this.serverList = this.serverList.filter(item => item.remark !== this.deletingServerInfo?.remark)
          // 把服务器列表存入Preference中
          this.preferencesManager?.put("serverList", JSON.stringify(this.serverList))
          this.preferencesManager?.flush()
          if (this.deletingServerInfo?.accessToken === Common.embyAccessToken) {
            Common.embyAccessToken = ''
            Global.currentServerInfo = undefined
            // 把当前使用的ServerInfo存入Preference
            this.preferencesManager?.put("currentServer", "")
            this.preferencesManager?.flush()
          }
          this.deletingServerInfo = undefined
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

  aboutToAppear(): void {
    this.preferencesManager = new PreferencesManager(getContext())
    if (this.preferencesManager?.has("serverList")) {
      this.serverList = JSON.parse(this.preferencesManager?.get("serverList", "") as string) as ServerInfoData[]
    }

  }

  aboutToDisappear(): void {

  }

  // 去首页
  gotoHome: () => void = () => {
  }
  // 刷新首页数据
  refreshHome: () => void = () => {
  }
  sheetOption: SheetOptions = {
    height: SheetSize.FIT_CONTENT,
    width: "100%",
    blurStyle: BlurStyle.Thick,
    showClose: true,
    title: { title: $r('app.string.add_server') },
    preferType: SheetType.BOTTOM,
    shouldDismiss: ((sheetDismiss: SheetDismiss) => { // 关闭按钮
      console.log("bind sheet shouldDismiss")
      sheetDismiss.dismiss()
    }),
    onWillDismiss: ((DismissSheetAction: DismissSheetAction) => {
      if (DismissSheetAction.reason == DismissReason.SLIDE_DOWN) {
        DismissSheetAction.dismiss() //注册dismiss行为
      }
    }),
    onWillSpringBackWhenDismiss: ((SpringBackAction: SpringBackAction) => {
      //没有注册springBack, 下拉半模态页面无回弹行为
      // SpringBackAction.springBack()
    }),
  }

  wholeAddr(): string {
    return (this.isHttps ? "https" : "http") + "://" + this.serverAddr + ":" + this.serverPort
  }

  onConfirm = async () => {
    if (this.isConfirmLoading) {
      UiUtils.toast("加载中，请稍后")
      return
    }
    if (!StringUtil.isNullStr(this.serverName) || !StringUtil.isNullStr(this.serverAddr) ||
      !StringUtil.isNullStr(this.serverPort) || !StringUtil.isNullStr(this.serverUserName)
    ) {
      // 去重判断
      const existIndex = this.serverList.findIndex(item => item.remark === this.serverName)
      if (existIndex !== -1) {
        UiUtils.toast("同名服务器已存在")
        return
      }
      let serverInfo = new ServerInfoData(
        'emby',
        this.serverName,
        this.serverAddr,
        this.serverPort,
        this.serverUserName,
        this.serverPassword,
        this.isHttps
      );
      this.isConfirmLoading = true
      const response: ResponseResult = await LoginRequest.login({
        baseUrl: this.wholeAddr(),
        userName: this.serverUserName as string,
        password: this.serverPassword as string,
      })
      if (response.errorCode !== 0) {
        UiUtils.toast("登录失败")
        return
      }
      this.isConfirmLoading = false
      if (!response.errorCode) {
        const loginData: AuthenticateByNameResponse = response.data as AuthenticateByNameResponse
        const accessToken = loginData.AccessToken
        if (!StringUtil.isNullStr(accessToken)) {
          // 把登录结果相关数据也存进去
          serverInfo.loginInfo = loginData
          serverInfo.accessToken = accessToken
          this.serverList.push(serverInfo)
          // 把服务器列表存入Preference中
          this.preferencesManager?.put("serverList", JSON.stringify(this.serverList))
          this.preferencesManager?.flush()
          this.showAdd = false
          this.clearCurrentServerInfo()
        } else {
          UiUtils.toast('登录服务器失败')
        }
      } else {
        UiUtils.toast('登录服务器失败:' + response.errorMsg)
      }
    } else {
      UiUtils.toast('请填写完整数据')
    }
  }
  // 清除当前已填写的信息
  clearCurrentServerInfo = () => {
    this.serverName = '';
    this.serverAddr = '';
    this.serverPort = '';
    this.serverUserName = '';
    this.serverPassword = '';
    this.isHttps = false;
  }

  // 添加/修改服务器模态
  @Builder
  sheetView() {
    Column() {
      Column() {
        InputGroup({
          title: $r('app.string.media_server_name'),
          text: this.serverName,
          placeHolder: $r('app.string.placeholder_server_name'),
          onTextChange: value => {
            this.serverName = value
          }
        })
      }
      .padding({ right: "10vp", left: "10vp" })

      Row() {
        Toggle({ type: ToggleType.Switch, isOn: this.isHttps })
          .selectedColor('#007DFF')
          .switchPointColor('#FFFFFF')
          .onChange((isOn: boolean) => {
            this.isHttps = isOn
          })
        Text($r("app.string.use_https")) {
        }
        .fontSize("12fp")
        .fontWeight(600)
        .margin({ left: "5vp" })

        Text(this.wholeAddr()) {
        }
        .fontSize("12fp")
        .flexGrow(1)
        .textAlign(TextAlign.End)
        .margin({ left: "5vp" })
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .padding({ right: "10vp", left: "10vp" })
      .margin({ top: "10vp" })
      .width("100%")

      Flex() {
        Column() {
          InputGroup({
            title: $r('app.string.server_addr'),
            text: this.serverAddr,
            placeHolder: "192.168.1.2",
            onTextChange: value => {
              this.serverAddr = value
            }
          })
        }
        .width("500vp")
        .margin({ right: '5vp' })

        Column() {
          InputGroup({
            title: $r('app.string.port'),
            text: this.serverPort,
            placeHolder: $r('app.string.port8096'),
            maxLength: 5,
            onTextChange: value => {
              this.serverPort = value
            }
          })
        }
        .flexGrow(1)
      }
      .padding({ right: "10vp", left: "10vp" })
      .margin({ top: "10vp" })

      Column() {
        InputGroup({
          title: $r('app.string.username'),
          text: this.serverUserName,
          placeHolder: $r('app.string.username'),
          onTextChange: value => {
            this.serverUserName = value
          }
        })
      }
      .padding({ right: "10vp", left: "10vp" })
      .margin({ top: "10vp" })

      Column() {
        InputGroup({
          title: $r('app.string.password'),
          text: this.serverPassword,
          placeHolder: $r('app.string.password_can_emby'),
          inputType: InputType.Password,
          onTextChange: value => {
            this.serverPassword = value
          }
        })
      }
      .padding({ right: "10vp", left: "10vp" })
      .margin({ top: "10vp" })
    }
    .width("100%")

    Flex({ alignItems: ItemAlign.Center, direction: FlexDirection.Column, justifyContent: FlexAlign.Center }) {
      Button() {
        if (this.isConfirmLoading) {
          Row() {
            LoadingProgress().width(20).height(20).margin({ left: 12 }).color(0xFFFFFF)
            Text($r('app.string.loading')).fontSize(14).fontColor(0xffffff).margin({ left: 5, right: 12 })
          }.alignItems(VerticalAlign.Center).width(90).height(40).justifyContent(FlexAlign.Center)
        } else {
          Text($r('app.string.confirm'))
            .fontSize(14)
            .fontColor(0xffffff)
            .margin({ left: 5, right: 12 })
            .width(90)
            .height(40)
            .alignSelf(ItemAlign.Center)
            .textAlign(TextAlign.Center)
        }
      }
      .buttonStyle(ButtonStyleMode.EMPHASIZED)
      .onClick(this.onConfirm)
      .width("50%")
    }
    .padding({ right: "10vp", left: "10vp" })
    .margin({ top: "20vp", bottom: 50 })

  }

  @Builder
  itemEnd(serverInfoData: ServerInfoData) {
    Row() {
      SymbolGlyph($r('sys.symbol.trash_fill'))
        .fontSize("28fp")
        .fontColor([Color.Red])
        .onClick(() => {
          this.deletingServerInfo = serverInfoData
          this.confirmDialog.open()
        })
    }.padding("4vp").justifyContent(FlexAlign.SpaceEvenly)
  }

  @Builder
  ServerListItem(serverInfo: ServerInfoData, icon: Resource = $r('app.media.ic_emby'), onClick: Function = () => {
  }) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row() {
        Image(icon)
          .width('30vp')
          .height('30vp')
          .margin({ right: '10vp' })
        Column() {
          Text('emby - ' + serverInfo.remark)
            .width("100%")
            .textAlign(TextAlign.Start)
            .margin({ bottom: "8vp" })
            .fontColor($r('app.color.text_main'))
            .fontSize("15fp")
          Text(serverInfo.username + ' - ' + Common.getWholeUrl(serverInfo))
            .width("100%")
            .textAlign(TextAlign.Start)
            .fontColor($r('app.color.text_tip'))
            .fontSize("12fp")
        }
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding({ right: "5vp", left: "5vp" })
    }
    .transition({ type: TransitionType.Delete, opacity: 0 })
    .swipeAction({
      end: {
        builder: () => {
          this.itemEnd(serverInfo)
        },
        onAction: () => {
          animateTo({ duration: 1000 }, () => {
            // let index = this.serverList.indexOf(serverInfo)
            // this.serverList.splice(index, 1)
          })
        },
        actionAreaDistance: 0,
        onEnterActionArea: () => {

        },
        onExitActionArea: () => {

        }
      }
    })
    .height('65vp')
    .onClick(event => onClick())
  }

  @Builder
  serverListView() {
    Column() {
      List({ space: "10vp", initialIndex: 0 }) {
        ForEach(this.serverList, (item: ServerInfoData, index: number) => {
          this.ServerListItem(item, $r('app.media.ic_emby'), () => {
            // 存储当前登录的服务器信息
            Common.embyAccessToken = item.loginInfo?.AccessToken || ''
            Global.currentServerInfo = item
            // 把当前使用的ServerInfo存入Preference
            this.preferencesManager?.put("currentServer", JSON.stringify(item))
            this.preferencesManager?.flush()
            this.gotoHome()
          })
        })
      }
      .width('100%')
      .multiSelectable(true)
    }
    .padding({
      right: '10vp',
      left: '10vp',
      top: '5vp',
      bottom: '5vp'
    })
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
          .onClick(() => this.showAdd = true)
          .bindSheet($$this.showAdd, this.sheetView(), this.sheetOption)
        SymbolGlyph($r('sys.symbol.dot_grid_2x2'))
          .fontSize(16)
          .fontColor([$r('app.color.text_main')])
          .margin({ left: "10vp" })
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_main'))

      Divider()
        .height(1)
      Column() {
        if (this.serverList.length > 0) {
          Text($r('app.string.saved'))
            .fontSize('14fp')
            .margin("10vp")
          this.serverListView()
        } else {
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