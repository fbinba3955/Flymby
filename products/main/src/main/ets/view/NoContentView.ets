/**
 * 无内容显示时的展位页面
 */
@Component
export default struct NoContentView {
  content: string | Resource = '无内容'
  flagIcon: Resource = $r('app.media.empty')
  showButton: boolean = false
  buttonText: string | Resource = ''
  onButtonEvent: () => void = () => {
  }

  build() {
    Column() {
      Image(this.flagIcon)
        .autoResize(true)
        .height(60)
        .width(60)
        .margin({ bottom: 10 })
      Text(this.content)
        .fontSize(12)
        .fontColor($r('app.color.text_tip'))
        .margin({ bottom: 10 })
      if (this.showButton) {
        Button(this.buttonText)
          .controlSize(ControlSize.SMALL)
          .buttonStyle(ButtonStyleMode.NORMAL)
          .onClick(() => {
            this.onButtonEvent();
          })
      }
    }
    .width("100%")
    .flexGrow(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}