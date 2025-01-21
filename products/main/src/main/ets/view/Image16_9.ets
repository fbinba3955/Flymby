
@Component
struct Image16_9 {

  @Prop imageUrl: string = ''

  build() {
    Column() {
      Image("")// 直接加载网络地址，请填写一个具体的网络图片地址
        .alt($r('app.media.ic_placeholder2'))// 使用alt，在网络图片加载成功前使用占位图
        .objectFit(ImageFit.Cover)
        .height("72vp")
        .borderRadius("5vp")
    }
    .backgroundColor($r('app.color.red'))
    .width("128pv")
    .height("72vp")
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .borderRadius("5vp")
  }
}

export default Image16_9