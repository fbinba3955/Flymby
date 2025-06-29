@CustomDialog
struct LoadingDialogView {

  controller?: CustomDialogController

  @State loadingText: string | undefined = undefined

  build() {
    Column() {
      LoadingProgress()
        .color(Color.White)
        .width(30).height(30)
      if (this.loadingText) {
        Text(this.loadingText)
          .fontSize(12)
          .fontColor($r('app.color.text_light'))
          .margin({top: 5})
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

export default LoadingDialogView
