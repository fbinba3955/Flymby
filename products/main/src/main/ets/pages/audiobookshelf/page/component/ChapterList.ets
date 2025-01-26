import { AudioFile, ItemResp } from "../../model/resp/ItemResp"

@Component
export struct ChapterList {

  @Prop checkedChapters: AudioFile[] = []
  @Prop detailInfo: ItemResp | undefined = undefined
  @Prop currentAudioFile: AudioFile | undefined = undefined

  onItemClick: (chapter: AudioFile) => void = () => {
  };

  build() {
    List({ space: "10vp", initialIndex: 0 }) {
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        ForEach(this.checkedChapters, (chapter: AudioFile, index) => {
          ListItem({ style: ListItemStyle.CARD }) {
            Column() {
              Row() {
                Text((chapter?.index || 0) + "")
                  .fontSize(11)
                  .fontColor($r('app.color.text_main'))
                  .padding({ left: 5, right: 5 })
                  .margin({ right: 10 })
                  .maxLines(2)
                Text(this.detailInfo?.media?.chapters?.[(chapter?.index || 1) - 1]?.title || '')
                  .fontSize(11)
                  .fontColor($r('app.color.text_main'))
                  .maxLines(2)
                  .layoutWeight(1)
                if (this.currentAudioFile?.ino === chapter.ino) {
                  SymbolGlyph()
                    .fontSize(12)
                    .fontColor([$r('app.color.text_main')])
                    .margin({ right: 10 })
                }
              }
              .alignItems(VerticalAlign.Center)
              .justifyContent(FlexAlign.Start)
              .width("100%")
              .layoutWeight(1)
              Divider()
                .height(1)
                .color($r('app.color.divide'))
            }
            .width("100%")
          }
          .height(40)
          .onClick(() => {
            this.onItemClick(chapter)
          })
        })
      }
    }
  }
}