import { DialogUtil } from "@pura/harmony-utils"
import ImageView from "../../../../view/ImageView"
import { AbsRequest } from "../../api/AbsRequest"
import { ItemResp } from "../../model/resp/ItemResp"

// 封面与标题
@Component
export struct CoverContent {

  @Prop itemId: string = ''
  @Prop titleFull: string = ''
  @Prop subTitleFull: string = ''
  @Prop detailInfo: ItemResp | undefined = undefined

  build() {
    Column() {
      // 封面
      Column() {
        ImageView({ imageUrl: AbsRequest.createCoverUrl(this.itemId || '') })
          .width(300)
          .height(300)
      }
      .margin({ top: 10 })
      // 标题与简介
      this.buildContentView()
    }
  }

  @Builder
  buildContentView() {
    Column() {
      Text(this.titleFull)
        .fontWeight(FontWeight.Bold)
        .fontSize(24)
        .maxLines(2)
      Text(this.subTitleFull)
        .fontSize(16)
        .maxLines(2)
        .margin({ top: 10 })
      Text(this.detailInfo?.media?.metadata?.description || '')
        .fontSize(14)
        .maxLines(4)
        .width(300)
        .fontColor($r('app.color.text_tip'))
        .margin({ top: 10 })
        .onClick(() => {
          DialogUtil.showConfirmDialog({
            title: "简介",
            message: this.detailInfo?.media?.metadata?.description || '',
            confirm: "确定",
            onAction: () => {

            }
          })
        })
    }
    .width(350)
    .id('column_info')
    .margin({ top: 20 })
    .alignItems(HorizontalAlign.Center)
  }
}