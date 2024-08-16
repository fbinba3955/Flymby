/**
 * 最新更新视图
 */
import { CommonRequest } from '../../../api/emby/CommonRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import { GetImageUrlByIdRequestData } from '../../../viewmodel/common/GetImageUrlByIdRequestData'
import { LatestRecordResponse } from '../../../viewmodel/response/LatestRecordResponse'
import router from '@ohos.router'
import SmallCircleText from '../../../view/SmallCircleText'

@Component
struct LatestRecordComponent {

  @Prop title: string = ""
  @Prop infos: LatestRecordResponse[] = []
  @Prop userId: string = ""

  createImageUrlParams = (itemId: string) => {
    const getImageParams: GetImageUrlByIdRequestData = {
      itemId: itemId,
      params: {
        "MaxWidth": 400,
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
              Stack({alignContent: Alignment.TopEnd}){
                Image(CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id)))// 直接加载网络地址，请填写一个具体的网络图片地址
                  .alt($r('app.media.ic_no_image_9_16'))// 使用alt，在网络图片加载成功前使用占位图
                  .height("130vp")
                  .width("90vp")
                  .objectFit(ImageFit.Cover)
                  .autoResize(true)
                  .backgroundColor($r('app.color.bg_placeholder'))
                  .borderRadius("5vp")
                  .margin({bottom: "5vp"})
                if (item.UserData?.UnplayedItemCount > 0) {
                  SmallCircleText({text: item.UserData?.UnplayedItemCount + ""})
                }
              }
              Text(item.Name?.length > 6 ? item.Name.substring(0, 6) + '…' : item.Name)
                .fontSize("10fp")
                .fontColor($r('app.color.text_main'))
                .width("90pv")
                .maxLines(1)
            }
            .margin({ right: "8vp" })
            .alignItems(HorizontalAlign.Start)
            .clickEffect(CommonStyles.itemClickEffect)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/home/media/EmbyEpisodeDetail', // 目标url
                params: {
                  "userId": this.userId,
                  "itemId": item.Id
                }
              }, router.RouterMode.Single, (err) => {
                if (err) {
                  console.error(`Invoke pushUrl failed, code is ${err.code}, message is ${err.message}`);
                  return;
                }
                console.info('Invoke pushUrl succeeded.');
              });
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