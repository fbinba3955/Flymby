import { promptAction } from '@kit.ArkUI';

/**
 * 收藏页面
 */
@Component
struct Collection {

  build() {
    Column(){
      Column() {
        Image($r('app.media.ic_no_image_16_9'))
          .width("128pv")
          .height("72vp")
          .objectFit(ImageFit.Cover)
          .backgroundColor($r('app.color.background_main'))
          .borderRadius("5vp")
          .margin({bottom: "5vp", top: "50vp"})
        Text("可点击的组件")
          .fontSize("10fp")
          .fontColor($r('app.color.text_main'))
      }
      .margin({ right: "8vp" })
      .alignItems(HorizontalAlign.Start)
      .clickEffect({
        scale: 0.9,
        level: ClickEffectLevel.LIGHT
      })
      .onClick(() => {
        promptAction.showToast({
          message: "已经点击了",
          duration: 3000,
        });
      })
    }
    .width('100%')
    .height('100%')
  }
}

export default Collection;