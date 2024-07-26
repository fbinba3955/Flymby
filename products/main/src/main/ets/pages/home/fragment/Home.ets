@Component
struct Home {
  @State hasData: boolean = false
  @State title: Resource | string = $r('app.string.welcome_use')

  @Builder
  noContentView() {
    Column() {
      Row() {
        Text(this.title)
          .fontWeight(600)
          .fontSize(18)
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_light'))

      Divider()
        .height(1)
      Column() {
        Image($r('app.media.empty'))
          .autoResize(true)
          .height(60)
          .width(60)
          .margin({ bottom: 10 })
        Text('没有选择Emby服务器')
          .fontSize(12)
          .fontColor($r('app.color.text_tip'))
          .margin({ bottom: 10 })
        Button('去选择')
          .controlSize(ControlSize.SMALL)
          .buttonStyle(ButtonStyleMode.NORMAL)
      }
      .width("100%")
      .flexGrow(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
    }
    .width("100%")
    .height("100%")
  }

  @Builder
  mainView() {
    Column() {
    }
    .width("100%")
    .height("100%")
  }

  build() {
    Column() {
      this.noContentView()
    }
    .width("100%")
  }
}

export default Home;