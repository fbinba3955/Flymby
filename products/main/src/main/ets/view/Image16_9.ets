
@Component
struct Image16_9 {

  @Prop imageUrl: string = ''

  build() {
    Image(this.imageUrl)// 直接加载网络地址，请填写一个具体的网络图片地址
      .alt($r('app.media.ic_no_image_16_9'))// 使用alt，在网络图片加载成功前使用占位图
      .width("128pv")
      .height("72vp")
      .objectFit(ImageFit.Cover)
      .backgroundColor($r('app.color.background_main'))
      .borderRadius("5vp")
  }
}

export default Image16_9