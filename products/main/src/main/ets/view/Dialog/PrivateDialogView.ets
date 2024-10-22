import { UIUtils } from '@kit.ArkUI'

@CustomDialog
struct PrivateDialogView {
  cancel?: () => void
  confirm?: () => void
  gotoPrivate?: () => void
  controller: CustomDialogController

  build() {
    Column() {
      Text($r('app.string.info_protect'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_main'))
        .margin({ top: 5 })
      Text() {
        Span('欢迎使用Flymby，我们非常重视您的隐私保护，我们将严格遵守相关法律法规，保护您的个人信息安全。请仔细阅读《')
          .fontSize(12)
          .fontColor($r('app.color.text_main'))
        Span('隐私政策').fontColor(Color.Blue).fontSize(12)
          .onClick(() => {
            if (this.gotoPrivate) {
              this.gotoPrivate()
              return
            }
          })
        Span('》了解我们的隐私保护措施。若您对隐私政策有任何疑问，可以通过freedomnanjing@gmail.com联系我们。若同意，请点击“同意”继续使用我们的服务。若不同意，您将无法使用我们的服务。')
          .fontSize(12)
          .fontColor($r('app.color.text_main'))
      }
      .fontSize(12)
      .fontColor($r('app.color.text_main'))
      .margin({ top: 20 })

      Row() {
        Button() {
          Text($r('app.string.disagree'))
            .fontSize(14)
            .fontColor($r('app.color.text_light'))
            .onClick(() => {
              if (this.cancel) {
                this.cancel()
              }
            })
        }
        .width(100)
        .buttonStyle(ButtonStyleMode.NORMAL)
        .margin({ right: 20 })
        .padding({
          top: 10,
          bottom: 10,
          left: 20,
          right: 20
        })

        Button() {
          Text($r('app.string.agree'))
            .fontSize(14)
            .fontColor($r('app.color.text_light'))
            .onClick(() => {
              if (this.confirm) {
                this.confirm()
              }
            })
        }
        .width(100)
        .buttonStyle(ButtonStyleMode.EMPHASIZED)
        .padding({
          top: 10,
          bottom: 10,
          left: 20,
          right: 20
        })
      }
      .margin({ top: 20 })
    }
    .padding(30)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .borderRadius(10)
  }
}

export default PrivateDialogView