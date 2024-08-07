/**
 * 最新更新视图
 */
import { CommonRequest } from '../../../api/emby/CommonRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import Image16_9 from '../../../view/Image16_9'
import { GetImageUrlByIdRequestData } from '../../../viewmodel/common/GetImageUrlByIdRequestData'
import { LatestRecordResponse } from '../../../viewmodel/response/LatestRecordResponse'

@Component
struct LatestRecordComponent {

  @Prop title: string = ""
  @Prop infos: LatestRecordResponse[] = []

  createImageUrlParams = (itemId: string) => {
    const getImageParams: GetImageUrlByIdRequestData = {
      itemId: itemId,
      params: {
        "MaxWidth": 800,
      }
    };
    return getImageParams;
  }

  build() {
    Column() {
      Text(this.title)
        .margin({ bottom: "5vp" })
        .fontSize("16fp")
        .fontWeight(800)
        .fontColor($r('app.color.text_tip'))
      Scroll() {
        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.NoWrap }) {
          ForEach(this.infos, (item: LatestRecordResponse, index) => {
            Column() {
              Image(CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id)))// 直接加载网络地址，请填写一个具体的网络图片地址
                .alt($r('app.media.ic_no_image_16_9'))// 使用alt，在网络图片加载成功前使用占位图
                .height("120vp")
                .objectFit(ImageFit.Cover)
                .backgroundColor($r('app.color.background_main'))
                .borderRadius("5vp")
                .margin({bottom: "5vp"})
              Text(item.Name)
                .fontSize("10fp")
                .fontColor($r('app.color.text_main'))
                .maxLines(2)
            }
            .margin({ right: "8vp" })
            .alignItems(HorizontalAlign.Start)
            .clickEffect(CommonStyles.itemClickEffect)
          })
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .alignItems(HorizontalAlign.Start)
    .padding("10vp")
  }
}

export default LatestRecordComponent