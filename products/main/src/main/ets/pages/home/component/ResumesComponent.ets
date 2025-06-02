/**
 * 最近的播放记录
 */
import { CommonRequest } from '../../../api/emby/CommonRequest'
import { CommonStyles } from '../../../styles/CommonStyles'
import ImageView from '../../../view/ImageView'
import { GetImageUrlByIdRequestData } from '../../../viewmodel/common/GetImageUrlByIdRequestData'
import { Item, ResumesResponse } from '../../../viewmodel/home/ResumesResponse'

import { router } from '@kit.ArkUI';

interface mediaContentStr {
  mediaName: string,
  mediaContent: string,
}

interface gotoPlayerParams {
  mediaItem: Item
}

@Component
struct ResumesRecordComponent {

  @Consume('navPathStack') navPathStack:NavPathStack;

  @Prop resumes: ResumesResponse | undefined = undefined
  createImageUrlParams = (itemId: string) => {
    const getImageParams: GetImageUrlByIdRequestData = {
      itemId: itemId,
      params: {
        "MaxWidth": 500,
      }
    };
    return getImageParams;
  }

  getMediaContent(item: Item) {
    const result: mediaContentStr = {
      mediaName: '',
      mediaContent: ''
    }
    if (item.Type === 'Movie') {
      result.mediaName = item.Name
      result.mediaContent = ''
    } else {
      result.mediaName = item.SeriesName
      result.mediaContent = `S${item.ParentIndexNumber} - E${item.IndexNumber}`
    }
    return result
  }

  build() {
    Column() {
      Text($r('app.string.continue_play'))
        .margin({ bottom: "5vp" })
        .fontSize("16fp")
        .fontWeight(800)
        .fontColor($r('app.color.text_main'))
      Scroll() {
        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.NoWrap }) {
          ForEach(this.resumes?.Items, (item: Item, index) => {
            Column() {
              Flex({ alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center }) {
                Stack({alignContent: Alignment.Bottom}) {
                  ImageView({ imageUrl: CommonRequest.getImageUrlById(this.createImageUrlParams(item.Id)) })
                    .alignSelf(ItemAlign.Center)
                    .width("100%")
                    .height(110)
                  if (item?.UserData.PlayedPercentage && item?.UserData.PlayedPercentage > 5) {
                    Flex({alignItems: ItemAlign.End, justifyContent: FlexAlign.End}){
                      Progress({ value: item?.UserData.PlayedPercentage, total: 100, type: ProgressType.Linear })
                        .width("100%").height(8).backgroundColor($r('app.color.background_main'))
                        .style({ strokeWidth: 8}).margin({bottom: 10, left: 5, right: 5})
                    }
                    .width("100%").height(2)
                  }
                }.flexGrow(1)
              }
              .flexGrow(1)
              .margin({ bottom: "5vp" })
              .backgroundColor($r('app.color.background_main'))
              .borderRadius('5vp')

              Text(this.getMediaContent(item).mediaName)
                .fontSize(12)
                .fontColor($r('app.color.text_main'))
                .margin({ bottom: '2vp' })
              Text(this.getMediaContent(item).mediaContent)
                .fontSize(10)
                .fontColor($r('app.color.text_tip'))
            }
            .margin({ right: "8vp" })
            .alignItems(HorizontalAlign.Start)
            .width(180)
            .clickEffect(CommonStyles.itemClickEffect)
            .onClick(async () => {
              const params: Record<string, Object> = {
                "itemId": item.Id + "",
                "movieId": item.Id + "",
                "currentIndex": item.IndexNumber || -1,
                "seriesId": item.SeriesId + "",
                "videoType": item.Type + "",
              }
              this.navPathStack?.replacePathByName('EmbyEpisodeDetail', params)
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

export default ResumesRecordComponent
