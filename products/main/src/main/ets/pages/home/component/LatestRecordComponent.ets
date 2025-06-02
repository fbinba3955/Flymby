/**
 * 最新更新视图
 */
import { CommonRequest } from '../../../api/emby/CommonRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import { GetImageUrlByIdRequestData } from '../../../viewmodel/common/GetImageUrlByIdRequestData'
import { LatestRecordResponse } from '../../../viewmodel/response/LatestRecordResponse'
import router from '@ohos.router'
import SmallCircleText from '../../../view/SmallCircleText'
import ImageView from '../../../view/ImageView'

@Component
struct LatestRecordComponent {

  @Consume('navPathStack') navPathStack:NavPathStack;

  @Prop title: string = ""
  @Prop infos: LatestRecordResponse[] = []
  @Prop userId: string = ""

  createImageUrlParams = (itemId: string) => {
    const getImageParams: GetImageUrlByIdRequestData = {
      itemId: itemId,
      params: {
        "MaxWidth": 500,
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
        .fontColor($r('app.color.text_main'))
      Scroll() {
        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.NoWrap }) {
          ForEach(this.infos, (item: LatestRecordResponse, index) => {
            Column() {
              Stack({alignContent: Alignment.TopEnd}){
                ImageView({imageUrl: CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id))})
                  .margin({bottom: "5vp"})
                  .width(110)
                  .height(160)
                if (item.UserData?.UnplayedItemCount > 0) {
                  SmallCircleText({text: item.UserData?.UnplayedItemCount + ""})
                }
              }
              Text(item.Name)
                .fontSize(12)
                .fontColor($r('app.color.text_main'))
                .width("90pv")
                .maxLines(2)
            }
            .margin({ right: "8vp" })
            .alignItems(HorizontalAlign.Start)
            .clickEffect(CommonStyles.itemClickEffect)
            .width(110)
            .onClick(() => {
              const params: Record<string, Object> = {
                "movieId": item.Id + "",
                "seriesId": item.Id + "",
                "videoType": item.Type + "",
              }
              this.navPathStack?.pushPathByName('EmbyEpisodeDetail', params)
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

export default LatestRecordComponent
