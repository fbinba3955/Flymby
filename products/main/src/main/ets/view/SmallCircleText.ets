
@Component
struct SmallCircleText {

  @Prop text: string | Resource = ""

  build() {
    Text(this.text || "")
      .width("15vp")
      .height("15vp")
      .margin("4vp")
      .textAlign(TextAlign.Center)
      .fontColor($r('app.color.text_light'))
      .fontSize("8fp")
      .fontWeight(600)
      .backgroundColor($r('app.color.main'))
      .borderRadius("8vp")
  }
}

export default SmallCircleText