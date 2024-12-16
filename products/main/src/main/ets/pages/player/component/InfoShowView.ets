/**
 * 播放器 信息显示组件
 * @description:
 * @author shijianting
 * @date 2024/12/16 20:04
 */
import { SubTitleData } from "../../../viewmodel/media/SubTitleData";

@Component
export struct InfoShowView {

  @Builder customBuilder() {};
  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;

  @Prop centerTextShow: boolean;
  @Prop centerText: string;
  @Prop currentOneSubTitle: SubTitleData

  build() {
    RelativeContainer() {
      // 屏幕中间的提示
      if (this.centerTextShow) {
        Column() {
          Text(this.centerText)
            .fontSize(36)
            .fontColor($r('app.color.text_light'))
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 20,
          right: 20,
          top: 10,
          bottom: 10
        })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor($r('app.color.background_dark'))
        .opacity(0.6)
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
        })
        .margin({ top: 180 })
      }
      if (this.currentOneSubTitle) {
        Column() {
          Text(this.currentOneSubTitle.text)
            .fontSize(18)
            .fontColor($r('app.color.text_light'))
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 10,
          right: 10,
          top: 5,
          bottom: 5
        })
        .margin({ bottom: 100 })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor($r('app.color.background_dark'))
        .opacity(0.6)
        .alignRules({
          bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
          left: { anchor: "__container__", align: HorizontalAlign.Start },
          right: { anchor: "__container__", align: HorizontalAlign.End },
        })
      }
    }
    .width("100%").height("100%")
  }

}