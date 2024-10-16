import { promptAction, router } from '@kit.ArkUI';

/**
 * 收藏页面
 */
@Component
struct Collection {

  build() {
    Column(){
      Row() {
        Text(this.title)
          .fontWeight(600)
          .fontSize(18)
          .flexGrow(1)
      }
      .width("100%")
      .height("60vp")
      .padding("10vp")
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.background_main'))

      Divider()
        .height(1)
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
        router.pushUrl({
          url: 'pages/player/Player', // 目标url
          params: {
            "mediaItem": {}
          }
        }, router.RouterMode.Single, (err) => {
          if (err) {
            console.error(`Invoke pushUrl failed, code is ${err.code}, message is ${err.message}`);
            return;
          }
          console.info('Invoke pushUrl succeeded.');
        });
      })
    }
    .width('100%')
    .height('100%')
  }

  // 标题
  @State title: Resource | string = $r('app.string.collection')
}

export default Collection;