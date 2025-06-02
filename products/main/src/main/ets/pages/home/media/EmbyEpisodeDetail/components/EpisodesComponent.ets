import { EpisodesResponse } from '../../../../../viewmodel/response/EpisodesResponse';
import { Item } from '../../../../../viewmodel/home/ResumesResponse';
import { CommonRequest } from '../../../../../api/emby/CommonRequest';
import { ImageType } from '../../../../../viewmodel/enum/ImageEnum';
import { CommonStyles } from '../../../../../styles/CommonStyles';
import { curves } from '@kit.ArkUI';

@Component
export struct EpisodesComponent {
  @Prop mEpisodesInfo: EpisodesResponse | undefined;
  @Prop mCurrentEpisodeIndex: number;
  @Prop episodeWidth: number = 240;
  
  private episodeScroller: Scroller = new Scroller();
  onEpisodeClick?: (itemId: string, indexNumber: number) => void;
  onScrollerReady?: (scroller: Scroller, scrollToEpisode: (episodeIndex: number) => void) => void;

  aboutToAppear() {
    // 将scroller和滚动方法传递给父组件
    this.onScrollerReady?.(this.episodeScroller, this.scrollToEpisode.bind(this));
  }

  // 滚动到指定集数
  scrollToEpisode(episodeIndex: number) {
    // 从episodes中找到IndexNumber相同的条目，并获取其的index
    const indexInList = this.mEpisodesInfo?.Items?.findIndex(e => {
      return e.IndexNumber === episodeIndex
    }) || 0
    this.episodeScroller?.scrollTo({
      xOffset: ( this.episodeWidth + 10 ) * indexInList - 5,
      yOffset: 0,
      animation: { duration: 1000, curve: curves.interpolatingSpring(10, 1, 228, 30) }
    })
  }

  build() {
    // 剧集列表
    if (this.mEpisodesInfo?.Items && this.mEpisodesInfo?.Items.length > 0) {
      Scroll(this.episodeScroller) {
        Row() {
          ForEach(this.mEpisodesInfo?.Items, (item: Item) => {
            Column() {
              Stack() {
                Image(CommonRequest.getImageUrl({
                  itemId: item.Id || '',
                  maxWidth: 800,
                  imageType: ImageType.主要图片
                }))
                  .alt($r('app.media.ic_no_image_16_9'))
                  .width("100%")
                  .height("100%")
                  .objectFit(ImageFit.Cover)
                  .borderWidth(this.mCurrentEpisodeIndex === item.IndexNumber ? "2vp" : "0")
                  .borderColor($r('app.color.main'))
                  .borderRadius("5vp");
                if (item?.UserData?.PlayedPercentage &&
                  item?.UserData?.PlayedPercentage > 0) {
                  Flex({ alignItems: ItemAlign.End, justifyContent: FlexAlign.End }) {
                    Progress({
                      value: item?.UserData?.PlayedPercentage,
                      total: 100,
                      type: ProgressType.Ring
                    })
                      .width("16vp")
                      .color($r('app.color.main'))
                      .margin({ right: "5vp", bottom: '5vp' })
                      .backgroundColor($r('app.color.background_main'))
                      .style({ strokeWidth: 3 });
                  }.width("100%").height("100%");
                }
                if (item?.UserData?.Played) {
                  Flex({ alignItems: ItemAlign.Start, justifyContent: FlexAlign.End }) {
                    SymbolGlyph($r('sys.symbol.checkmark_circle_fill'))
                      .fontSize("16fp")
                      .fontColor([$r('app.color.main')])
                      .margin({ right: "5vp", top: '5vp' });
                  }.width("100%").height("100%");
                }
              }
              .width(this.episodeWidth)
              .height(135)
              .borderRadius("5vp")
              .margin({ bottom: "5vp" })
              .clickEffect(CommonStyles.itemClickEffect)
              .onClick(() => {
                this.onEpisodeClick?.(item.Id, item.IndexNumber)
              })

              Text(`${item.IndexNumber || '-'}.${item.Name}`)
                .fontColor($r('app.color.text_main'))
                .fontSize(12)
                .padding({ left: '2vp' })
                .maxLines(2)
                .margin({left: 3, right: 3})
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width(230)
            }
            .margin({ right: 10 })
            .alignItems(HorizontalAlign.Start);
          })
        }
        .alignItems(VerticalAlign.Top)
        .justifyContent(FlexAlign.Start)
        .margin({ bottom: "5vp", top: "5vp" });
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None);
    }
  }
} 