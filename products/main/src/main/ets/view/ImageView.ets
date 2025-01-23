import { LogUtil } from "@pura/harmony-utils"

@Component
struct ImageView {

  @Prop imageUrl: string | null = ''
  @Prop defaultImageFit: ImageFit = ImageFit.Cover

  @State state: string = 'init'

  build() {
    Image(this.imageUrl)// 直接加载网络地址，请填写一个具体的网络图片地址
      .alt($r('app.media.ic_placeholder2'))// 使用alt，在网络图片加载成功前使用占位图
      .objectFit(this.state === 'error' ? ImageFit.Contain : this.defaultImageFit)
      .backgroundColor(this.state === 'error' ? $r('app.color.bg_placeholder') : undefined)
      .borderRadius("5vp")
      .onError(() => {
        LogUtil.error('ImageView', '图片加载失败:',this.imageUrl )
        this.state = 'error'
      })
      .onComplete(() => {
        this.state = 'complete'
      })
  }
}

export default ImageView