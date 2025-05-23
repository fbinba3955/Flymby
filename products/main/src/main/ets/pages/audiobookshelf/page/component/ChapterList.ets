import Constants from "../../../../constants/Constants"
import { AudioParam } from "../../../../viewmodel/common/AudioParam"
import { AudioFile, ItemResp } from "../../model/resp/ItemResp"

@Component
export struct ChapterList {

  @Prop checkedChapters: AudioFile[] = []
  @Prop detailInfo: ItemResp | undefined = undefined
  @Prop currentAudioFile: AudioFile | undefined = undefined

  @StorageLink(Constants.SL_AUDIO_PARAM_LIST) audioParamList: AudioParam[] = [] // 播放列表
  @StorageLink(Constants.SL_AUDIO_LIST_INDEX) audioListIndex: number = 0

  onItemClick: (chapter: AudioFile) => void = () => {
  };

  isPlayItem: (chapter: AudioFile) => boolean = (chapter: AudioFile) => {
    return this.audioParamList?.[this.audioListIndex]?.ino === chapter.ino
  }

  build() {
    List({ space: "10vp", initialIndex: 0 }) {
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        ForEach(this.checkedChapters, (chapter: AudioFile, index) => {
          ListItem({ style: ListItemStyle.CARD }) {
            Column() {
              Row() {
                Text((chapter?.index || 0) + "")
                  .fontSize(11)
                  .fontColor(this.isPlayItem(chapter) ? $r('app.color.main') : $r('app.color.text_main'))
                  .fontWeight(this.isPlayItem(chapter) ? FontWeight.Bold : FontWeight.Normal)
                  .padding({ left: 5, right: 5 })
                  .margin({ right: 10 })
                  .maxLines(2)
                Text(this.detailInfo?.media?.chapters?.[(chapter?.index || 1) - 1]?.title || '')
                  .fontSize(11)
                  .fontColor(this.isPlayItem(chapter) ? $r('app.color.main') : $r('app.color.text_main'))
                  .fontWeight(this.isPlayItem(chapter) ? FontWeight.Bold : FontWeight.Normal)
                  .maxLines(2)
                  .layoutWeight(1)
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