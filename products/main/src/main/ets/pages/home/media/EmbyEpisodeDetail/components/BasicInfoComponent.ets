import { EpisodeDetailResponse } from '../../../../../viewmodel/response/EpisodeDetailResponse';
import StringUtil from '../../../../../utils/StringUtil';

@Component
export struct BasicInfoComponent {
  @Prop mSeriesDetail: EpisodeDetailResponse | undefined;
  @Prop mEpisodeDetail: EpisodeDetailResponse | undefined;

  build() {
    Column() {
      this.RankAndTime()
      this.Genres()
      this.Studio()
    }
    .width("100%")
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  RankAndTime() {
    // 评分 + 时间
    Row() {
      if (this.mSeriesDetail?.CommunityRating) {
        // 评分
        Row() {
          SymbolGlyph($r('sys.symbol.star_fill'))
            .normalSymbolGlyph()
            .margin({ right: "2vp" })
          Text(this.mSeriesDetail?.CommunityRating + "")
            .normalText()
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .margin({ right: "10vp" })
      }
      // 时间
      Row() {
        Text(StringUtil.getYearFromISODate(this.mSeriesDetail?.PremiereDate))
          .normalText()
        if (this.mSeriesDetail?.EndDate &&
          StringUtil.getYearFromISODate(this.mSeriesDetail?.EndDate) !==
          StringUtil.getYearFromISODate(this.mSeriesDetail?.PremiereDate)) {
          Text(" - " + StringUtil.getYearFromISODate(this.mSeriesDetail?.EndDate))
            .normalText()
        }
      }.margin({ right: "10vp" })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)

      if (this.mEpisodeDetail?.Size) {
        // 影片时长
        Row() {
          Text(StringUtil.formatTime(this.mEpisodeDetail?.RunTimeTicks))
            .normalText()
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .margin({ right: "10vp" })

      }
    }
    .normalContentRow()
  }

  @Builder
  Genres() {
    // 类型
    Row() {
      if (this.mSeriesDetail?.Genres && this.mSeriesDetail?.Genres.length > 0) {
        // 把Genres转化为字符串，用,分隔
        Text(this.mSeriesDetail?.Genres?.join(','))
          .fontSize("12fp")
          .fontColor($r('app.color.text_tip'))
      }
    }
    .normalContentRow()
  }

  @Builder
  Studio() {
    // 工作室
    Row() {
      if (this.mSeriesDetail?.Studios && this.mSeriesDetail?.Studios.length > 0) {
        // 把Studios转化为字符串，用,分隔
        Text(this.mSeriesDetail?.Studios?.map(o => o.Name).join(','))
          .fontSize("12fp")
          .fontColor($r('app.color.text_tip'))
      }
    }
    .normalContentRow()
  }
}

@Extend(Text)
function normalText() {
  .fontColor($r('app.color.text_main'))
  .fontSize("14vp")
}

@Extend(SymbolGlyph)
function normalSymbolGlyph() {
  .fontColor([$r('app.color.text_main')])
  .fontSize("14vp")
}

@Extend(Row)
function normalContentRow() {
  .width("100%")
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .margin({ bottom: "5vp" })
} 