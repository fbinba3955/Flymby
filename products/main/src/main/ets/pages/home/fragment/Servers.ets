/**
 * 服务器列表页面
 */
import InputGroup from '../../../view/InputGroup';

@Component
export default struct Servers {
  @State title: string | Resource = $r('app.string.media_server');
  @State showAdd: boolean = false;
  serverNameController: TextInputController = new TextInputController()
  @State serverName: string | Resource = '';
  @State serverAddr: string | Resource = '';
  @State serverPort: string | Resource = '';
  @State serverUserName: string | Resource = '';
  @State serverPassword: string | Resource = '';
  @State isHttps: boolean = false;

  wholeAddr(): string {
    return (this.isHttps ? "https" : "http") + "://" + this.serverAddr + ":" + this.serverPort
  }

  onConfirm = () => {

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
      Button($r('app.string.confirm'))
        .buttonStyle(ButtonStyleMode.EMPHASIZED)
        .onClick(this.onConfirm)
        .width("50%")
    }
    .padding({ right: "10vp", left: "10vp" })
    .margin({ top: "20vp" })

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
          .bindSheet($$this.showAdd, this.sheetView(), {
            height: SheetSize.MEDIUM,
            width: "100%",
            blurStyle: BlurStyle.Thick,
            showClose: true,
            title: { title: $r('app.string.add_server') },
            preferType: SheetType.CENTER,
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
          })
        SymbolGlyph($r('sys.symbol.dot_grid_2x2'))
          .fontSize(16)
          .fontColor([$r('app.color.text_main')])
          .margin({ left: "10vp" })
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_light'))

      Column() {
      }
      .width("100%")
      .flexGrow(1)
    }
    .width("100%")
    .height("100%")
    .flexGrow(1)
  }
}