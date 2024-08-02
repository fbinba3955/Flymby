/**
 * 继续观看组件
 */
@Component
struct ContinuePlayComponent {
  build() {
    Column() {
      Text($r('app.string.continue_play'))
        .margin({ bottom: "5vp" })
        .fontSize("16fp")
        .fontWeight(800)
        .fontColor($r('app.color.text_tip'))
      // Scroll() {
      //   Flex({ direction: FlexDirection.Row, wrap: FlexWrap.NoWrap }) {
      //     ForEach(this.mediaSortResult?.Items, (item: Item, index) => {
      //       Column() {
      //         Image(CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id)))// 直接加载网络地址，请填写一个具体的网络图片地址
      //           .alt($r('app.media.ic_no_image_16_9'))// 使用alt，在网络图片加载成功前使用占位图
      //           .width("128pv")
      //           .height("72vp")
      //           .objectFit(ImageFit.Cover)
      //           .backgroundColor($r('app.color.background_main'))
      //           .margin({ bottom: "5vp" })
      //           .borderRadius("5vp")
      //         Text(item.Name)
      //           .fontSize("12fp")
      //           .fontColor($r('app.color.text_main'))
      //       }
      //       .margin({ right: "8vp" })
      //       .alignItems(HorizontalAlign.Start)
      //     })
      //   }
      // }
      // .scrollable(ScrollDirection.Horizontal)
      // .scrollBar(BarState.Off)
    }
    .width("100%")
    .alignItems(HorizontalAlign.Start)
    .padding("10vp")
  }
}

export default ContinuePlayComponent