import { EpisodeDetailResponse } from '../../../../../viewmodel/response/EpisodeDetailResponse';

@Component
export struct DetailComponent {
  @Prop mEpisodeDetail: EpisodeDetailResponse | undefined;
  @Prop mSeriesDetail: EpisodeDetailResponse | undefined;
  
  onDetailClick?: () => void;

  build() {
    // 简介
    Row() {
      if (this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview) {
        Text(this.mEpisodeDetail?.Overview || this.mSeriesDetail?.Overview)
          .fontSize("12fp")
          .fontColor($r('app.color.text_main'))
          .lineHeight("20vp")
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
    }
    .normalContentRow()
    .margin({ top: "10vp" })
    .onClick(() => this.onDetailClick?.())
  }
}

@Extend(Row)
function normalContentRow() {
  .width("100%")
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .margin({ bottom: "5vp" })
} 