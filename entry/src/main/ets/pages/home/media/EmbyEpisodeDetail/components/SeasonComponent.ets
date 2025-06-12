import { SeasonResponse } from '../../../../../viewmodel/response/SeasonResponse';

interface MenuItem {
  value: string,
}

@Component
export struct SeasonComponent {
  @Prop mSeasons: SeasonResponse | undefined;
  @Prop seasonId: string | undefined;
  
  onSeasonSelect?: (index: number, text?: string) => void;

  build() {
    // 第几季
    Row() {
      if (this.mSeasons?.Items && this.mSeasons.Items?.length > 0) {
        Select(this.mSeasons?.Items?.map<MenuItem>(item => {
          return {
            value: item.Name || ''
          }
        }))
          .controlSize(ControlSize.SMALL)
          .selected(this.mSeasons?.Items?.findIndex(item => {
            return this.seasonId === item.Id
          }))
          .value(this.mSeasons?.Items?.find((item) => {
            return this.seasonId === item.Id
          })?.Name || '')
          .font({ size: 16, weight: 800 })
          .fontColor($r('app.color.text_main'))
          .selectedOptionFont({ size: 12, weight: 200 })
          .optionFont({ size: 12, weight: 200 })
          .space(2)
          .arrowPosition(ArrowPosition.END)
          .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
          .optionWidth(150)
          .onSelect(async (index: number, text?: string | undefined) => {
            this.onSeasonSelect?.(index, text)
          })
          .margin({ left: 0 })
      }
    }
    .normalContentRow()
    .margin({ top: "10vp" })
  }
}

@Extend(Row)
function normalContentRow() {
  .width("100%")
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .margin({ bottom: "5vp" })
} 