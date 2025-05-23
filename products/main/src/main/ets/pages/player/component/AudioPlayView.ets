import Constants from "../../../constants/Constants"
import { AudioParam } from "../../../viewmodel/common/AudioParam"
import { AudioMediaService } from "../AudioMediaService"
import { AudioPlayBottomBarView } from "./AudioPlayBottomBarView"

@Component
export struct AudioPlayView {

  build() {
    RelativeContainer() {
      AudioPlayBottomBarView({
        onChangeToFullscreen: () => {
          // 跳转到AudioPlaying页面
          this.navPathStack.pushPathByName('AudioPlaying', null)
        },
        onNextAudio: () => {
          this.audioListIndex = (this.audioListIndex + 1) % this.audioParamList.length
          this.audioMediaService.loadAssent(this.audioListIndex)
        },
        onPrevAudio: () => {
          this.audioListIndex = (this.audioListIndex - 1 + this.audioParamList.length) % this.audioParamList.length
          this.audioMediaService.loadAssent(this.audioListIndex)
        },
        onPlay: () => {
          this.audioMediaService.loadAssent(this.audioListIndex)
        },
        onPause: () => {
          this.audioMediaService.pause()
        }
      })
        .width("100%")
        .height(56)
        .alignRules({
          'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
        })
    }

  }

  @Consume('navPathStack') navPathStack: NavPathStack;

  @StorageLink(Constants.SL_AUDIO_PARAM_LIST) audioParamList: AudioParam[] = [] // 播放列表
  @StorageLink(Constants.SL_AUDIO_LIST_INDEX) audioListIndex: number = 0
  @StorageLink(Constants.SL_AUDIO_PLAYING) playing: boolean = false

  @State currentTime: number = 0
  @State totalTime: number = 0

  audioMediaService: AudioMediaService = AudioMediaService.getInstance()

  aboutToAppear(): void {

  }

}