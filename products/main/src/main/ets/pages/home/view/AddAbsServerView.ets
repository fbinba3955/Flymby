import ResponseResult from "../../../api/ResponseResult"
import StringUtil from "../../../utils/StringUtil"
import UiUtils from "../../../utils/UiUtil"
import InputGroup from "../../../view/InputGroup"
import { AbsRequest } from "../../audiobookshelf/api/AbsRequest"
import { AudioBookShelfLoginInfo } from "../../audiobookshelf/model/AudioBookShelfLoginInfo"
import { LoginResultResp } from "../../audiobookshelf/model/resp/LoginResultResp"

/**
 * 添加audioBookShelf服务器页面
 */
@Component
export struct AddAbsServerView {
  @State serverName: string = ""
  @State serverAddr: string = ""
  @State serverPort: string = ""
  @State serverUserName: string = ""
  @State serverPassword: string = ""
  @State isHttps: boolean = false
  @State isConfirmLoading: boolean = false
  @Prop serverList: AudioBookShelfLoginInfo[]
  absRequest: AbsRequest = new AbsRequest()

  @Builder
  customBuilder() {
  };

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  onSuccess: (value: AudioBookShelfLoginInfo) => void = () => {
  };
  onFail: (code: number, message: string) => void = () => {
  };

  wholeAddr(): string {
    return (this.isHttps ? "https" : "http") + "://" + this.serverAddr + ":" + this.serverPort
  }

  onConfirm = async () => {
    if (this.isConfirmLoading) {
      UiUtils.toast("加载中，请稍后")
      return
    }
    if (!StringUtil.isNullStr(this.serverName) || !StringUtil.isNullStr(this.serverAddr) ||
      !StringUtil.isNullStr(this.serverPort) || !StringUtil.isNullStr(this.serverUserName) ||
      !StringUtil.isNullStr(this.serverPassword)
    ) {
      // 去重判断
      const existIndex = this.serverList.findIndex(item => item.remark === this.serverName)
      if (existIndex !== -1) {
        UiUtils.toast("同名服务器已存在")
        return
      }
      const url = this.wholeAddr()
      let serverInfo = new AudioBookShelfLoginInfo(
        this.serverUserName,
        this.serverPassword,
        url
      );
      serverInfo.remark = this.serverName
      AbsRequest.baseUrl = url
      this.isConfirmLoading = true
      const response: ResponseResult = await this.absRequest.login(this.serverUserName, this.serverPassword)
      this.isConfirmLoading = false
      const data: LoginResultResp = response.data as LoginResultResp
      if (response.errorCode === 0) {
        const accessToken = data.user?.token as string
        if (!StringUtil.isNullStr(accessToken)) {
          serverInfo.token = accessToken
          this.onSuccess(serverInfo)
        } else {
          this.onFail(-1, "登录服务器失败")
        }
      } else {
        this.onFail(-2, '登录服务器失败:' + response.errorMsg)
      }
    } else {
      this.onFail(-3, '请填写完整数据')
    }
  }

  build() {
    Column() {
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
            placeHolder: $r('app.string.password'),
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
  }
}