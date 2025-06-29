@CustomDialog
struct TextDialog {

  controller?: CustomDialogController

  @State contentText: string | undefined = undefined

  build() {
    Column() {
      if (this.contentText) {
        Text(this.contentText)
          .fontSize(12)
          .fontColor($r('app.color.text_light'))
      }
    }
    .width(100)
    .height(100)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .borderRadius(10)
    .backgroundColor($r('app.color.background_dark'))
    .opacity(0.3)
  }
}

export default TextDialog