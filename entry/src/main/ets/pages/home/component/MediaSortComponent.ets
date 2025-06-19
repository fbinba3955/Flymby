import { CommonRequest } from '../../../api/emby/CommonRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import ImageView from '../../../view/ImageView'
import { GetImageUrlByIdRequestData } from '../../../viewmodel/common/GetImageUrlByIdRequestData'
import { Item, MediaSortResponse } from '../../../viewmodel/home/MediaSortResponse'

/**
 * 媒体分类组件
 */
@Component
struct MediaSortComponent {
  @Consume('navPathStack') navPathStack:NavPathStack;
  @Prop mediaSortResult: MediaSortResponse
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
      Text($r('app.string.my_media_sort'))
        .margin({ bottom: "5vp" })
        .fontSize("16fp")
        .fontWeight(800)
        .fontColor($r('app.color.text_main'))
      Scroll() {
        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.NoWrap }) {
          ForEach(this.mediaSortResult?.Items, (item: Item, index) => {
            Column() {
              ImageView({imageUrl: CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id))})
                .margin({bottom: "5vp"})
                .width("100%")
                .height(100)
              Text(item.Name)
                .fontSize("12fp")
                .fontColor($r('app.color.text_main'))
            }
            .margin({ right: "8vp" })
            .width(180)
            .alignItems(HorizontalAlign.Start)
            .clickEffect(CommonStyles.itemClickEffect)
            .onClick(() => {
              const params: Record<string, Object> = {
                "ParentId": item.Id + "",
                "ParentName": item.Name,
              }
              this.navPathStack?.pushPathByName('MediaStorePage', params)
            })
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

export default MediaSortComponent
