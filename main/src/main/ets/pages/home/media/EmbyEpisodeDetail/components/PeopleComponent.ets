import { EpisodeDetailResponse, Person } from '../../../../../viewmodel/response/EpisodeDetailResponse';
import { CommonRequest } from '../../../../../api/emby/CommonRequest';
import { ImageType } from '../../../../../viewmodel/enum/ImageEnum';
import { CommonStyles } from '../../../../../styles/CommonStyles';

@Component
export struct PeopleComponent {
  @Prop mSeriesDetail: EpisodeDetailResponse | undefined;
  @Prop mEpisodeDetail: EpisodeDetailResponse | undefined;
  
  onPersonClick?: (personId: string) => void;

  PeopleModel(): Person[] {
    return this.mSeriesDetail?.People || this.mEpisodeDetail?.People || [];
  }

  build() {
    // 导演 + 演员
    if (this.PeopleModel().length > 0) {
      Column() {
        Row() {
          Text($r('app.string.actor'))
            .fontSize("16fp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800);
        }.width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .padding({ top: "10vp", bottom: "5vp" });

        Scroll() {
          Row() {
            ForEach(this.PeopleModel(), (person: Person) => {
              Column() {
                Image(CommonRequest.getImageUrl({
                  itemId: person.Id || '',
                  maxWidth: 200,
                  imageType: ImageType.主要图片
                }))
                  .width("90vp")
                  .height("120vp")
                  .alt($r('app.media.ic_no_image_9_16'))
                  .objectFit(ImageFit.Cover)
                  .margin({ bottom: "5vp" })
                  .borderRadius("5vp");
                Text(person.Name)
                  .fontColor($r('app.color.text_main'))
                  .fontSize("12vp")
                  .fontWeight(200)
                  .margin({ bottom: "5vp" })
                  .width("90vp")
                  .textAlign(TextAlign.Center)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
                Text(person.Role)
                  .fontSize("10fp")
                  .fontColor($r('app.color.text_tip'))
                  .width("90vp")
                  .maxLines(1)
                  .textAlign(TextAlign.Center)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });
              }
              .margin({ right: "10vp" })
              .alignItems(HorizontalAlign.Start)
              .clickEffect(CommonStyles.itemClickEffect)
              .onClick(() => {
                this.onPersonClick?.(person?.Id + "")
              })
            })
          }
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.Start)
          .margin({ bottom: "5vp" })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }.width("100%")
      .alignItems(HorizontalAlign.Start)
      .margin({ top: "10vp" })
    }
  }
} 