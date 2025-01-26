import { ChapterGroupItem } from "../../model/data/ChapterGroupItem"
import { ItemResp } from "../../model/resp/ItemResp"
import { LogUtil } from "@pura/harmony-utils"

@Component
export struct ChapterHeader {

  @Prop detailInfo: ItemResp | undefined = undefined
  @Prop chapterGroup: ChapterGroupItem[] = []
  @Prop checkedGroupIndex: number = 0
  @Prop screenMode: number = 0

  @Builder
  customBuilder() {
  };

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  onGroupChange: (index: number) => void = () => {
  };

  build() {
    List({ space: "10vp", initialIndex: 0 }) {
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        ListItem({ style: ListItemStyle.CARD }) {
          Row() {
            Row() {
              Text($r('app.string.chapter'))
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
            }
            .flexGrow(1)

            Text("共" + this.detailInfo?.media?.chapters?.length + '章')
              .fontSize(14)
          }
          .width("100%")
          .alignItems(VerticalAlign.Bottom)
          .justifyContent(FlexAlign.Start)
        }
        if (this.chapterGroup.length > 1) {
          ListItem() {
            Column() {
              Scroll() {
                Row() {
                  ForEach(this.chapterGroup, (group: ChapterGroupItem, index) => {
                    Button(group.label, { type: ButtonType.Capsule, stateEffect: false })
                      .fontColor($r('app.color.text_main'))
                      .fontWeight(this.checkedGroupIndex === index ? FontWeight.Bold : FontWeight.Normal)
                      .borderWidth(this.checkedGroupIndex === index ? 1 : 0)
                      .borderColor($r('app.color.text_main'))
                      .fontSize(10)
                      .backgroundColor($r('app.color.background_main_3'))
                      .height(25)
                      .margin({ right: 5 })
                      .onClick(() => {
                        LogUtil.info('ChapterHeader', 'onGroupChange', index+"")
                        if (this.checkedGroupIndex === index) {
                          return
                        }
                        this.onGroupChange(index)
                      })
                  })
                }
                .padding({
                  right: 10,
                  left: 10,
                  top: 5,
                  bottom: 5
                })
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.Start)
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width("100%")
            }
            .alignItems(HorizontalAlign.Start)
            .width("100%")
          }
        }
      }
    }
  }

}