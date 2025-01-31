import Constants from "../../constants/Constants"
import { AudioParam } from "../../viewmodel/common/AudioParam"
import { window } from "@kit.ArkUI"
import ImageView from "../../view/ImageView"
import UiUtils, { WindowInfo } from "../../utils/UiUtil"

@Builder
export function AudioPlayingBuilder(name: string) {
  AudioPlaying()
}

@Component
export struct AudioPlaying {

  build() {
    NavDestination() {
      Stack() {
        Image($r('app.media.bg_audio_player'))
          .size({
            height : '120%',
          })
          .aspectRatio(1)
          .opacity(0.5)
        Column() {
          Row() {
            SymbolGlyph($r('sys.symbol.arrow_left'))
              .fontSize(28)
              .fontColor([$r('app.color.text_main')])
              .onClick(() => {
                this.navPathStack?.pop()
              })
          }
          Column() {
            ImageView({
              imageUrl: this.selectedAudioParam().coverUrl,
            })
              .height(300)
              .width(300)
          }
          .margin({ top: 20 })
          .padding({ top: 20, bottom: 20, left: 20, right: 20 })
          .width("100%")
          Text("test")
            .fontSize(20)
            .fontColor($r('app.color.text_main'))
            .margin({ top: 20 })
        }
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
        .height("100%")
        .width("100%")
      }
      .height("100%")
      .width("100%")
    }
    .hideTitleBar(true)
    .onWillAppear(() => {
      this.onWillAppear()
    })
    .onWillDisappear(() => {
      this.onWillDisappear()
    })
    .onHidden(() => {
      this.onHidden()
    })
    .onShown(() => {
      this.onShown()
    })
  }

  onShown() {
  }

  onHidden() {
  }

  onWillDisappear() {
    // window.getLastWindow(getContext(this)).then((lastWindow) => {
    //   lastWindow.setWindowSystemBarEnable(["status", "navigation"]);
    // })
  }

  onWillAppear() {
    // window.getLastWindow(getContext(this)).then((lastWindow) => {
    //   lastWindow.setWindowSystemBarEnable([]);
    // })
    this.windowInfo = UiUtils.setOrientationListener(getContext(this), (windowInfo: WindowInfo) => {
      this.windowInfo = windowInfo
    })
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  @StorageLink(Constants.SL_AUDIO_PARAM_LIST) audioParamList: AudioParam[] = [] // 播放列表
  @StorageLink(Constants.SL_AUDIO_LIST_INDEX) audioListIndex: number = 0
  @StorageLink(Constants.SL_AUDIO_PLAYING) playing: boolean = false

  @State windowInfo: WindowInfo | undefined = undefined

  selectedAudioParam() {
    return this.audioParamList[this.audioListIndex] || {} as AudioParam
  }

}