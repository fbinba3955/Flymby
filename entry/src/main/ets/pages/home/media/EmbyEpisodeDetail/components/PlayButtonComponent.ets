import { EpisodeDetailResponse } from '../../../../../viewmodel/response/EpisodeDetailResponse';
import { CommonStyles } from '../../../../../styles/CommonStyles';

@Component
export struct PlayButtonComponent {
  @Prop mEpisodeDetail: EpisodeDetailResponse | undefined;
  @Prop mCurrentIndex: number | undefined;
  
  onPlay?: (currentIndex: number | undefined) => void;
  onChangePlayed?: (played: boolean) => Promise<void>;
  onChangeFavorite?: (favorite: boolean) => Promise<void>;

  // 当前剧集是否存在播放进度
  isCurrentEpisodeHasPlayPercent(): boolean {
    return !!(this.mEpisodeDetail?.UserData?.PlayedPercentage && this.mEpisodeDetail?.UserData?.PlayedPercentage > 0)
  }

  build() {
    // 播放按钮
    Row() {
      Button({ type: ButtonType.Normal }) {
        Row() {
          SymbolGlyph($r('sys.symbol.play_fill'))
            .normalSymbolGlyph()
            .fontSize("16fp")
            .fontColor([$r('app.color.text_light')])
            .margin({ right: "5vp" })
          Text(this.isCurrentEpisodeHasPlayPercent() ? $r('app.string.continue_play2') : $r('app.string.start_play'))
            .fontSize("16fp")
            .fontWeight(800)
            .fontColor($r('app.color.text_light'))
            .padding("10vp")
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
      }
      .width("200vp")
      .buttonStyle(ButtonStyleMode.EMPHASIZED)
      .borderRadius("8vp")
      .onClick(() => {
        this.onPlay?.(this.mCurrentIndex)
      })

      Row() {
        // 是否已观看
        SymbolGlyph(this.mEpisodeDetail?.UserData?.Played ? $r('sys.symbol.checkmark_circle_fill') :
        $r('sys.symbol.checkmark_circle'))
          .fontSize("20fp")
          .fontColor(this.mEpisodeDetail?.UserData?.Played ? [$r('app.color.main')] : [$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .clickEffect(CommonStyles.itemClickEffect)
          .onClick(async () => {
            this.onChangePlayed?.(!this.mEpisodeDetail?.UserData?.Played)
          })
        // 是否收藏
        SymbolGlyph(this.mEpisodeDetail?.UserData?.IsFavorite ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
          .fontSize("20fp")
          .fontColor(this.mEpisodeDetail?.UserData?.IsFavorite ? [$r('app.color.main')] : [$r('app.color.text_main')])
          .margin({ left: "10vp" })
          .clickEffect(CommonStyles.itemClickEffect)
          .onClick(async () => {
            this.onChangeFavorite?.(!this.mEpisodeDetail?.UserData?.IsFavorite)
          })
      }
      .flexGrow(1)
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }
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