import StringUtil from "../../../utils/StringUtil"
import ImageView from "../../../view/ImageView"
import { AudioParam } from "../../../viewmodel/common/AudioParam"
import { displaySync } from "@kit.ArkGraphics2D"
import Constants from "../../../constants/Constants"

@Component
export struct AudioPlayBottomBarView {

  @StorageLink(Constants.SL_AUDIO_PARAM_LIST) audioParamList: AudioParam[] = [] // 播放列表
  @StorageLink(Constants.SL_AUDIO_LIST_INDEX) audioListIndex: number = 0
  @StorageLink(Constants.SL_AUDIO_PLAYING) @Watch('animationFun') playing: boolean = false
  @StorageLink(Constants.SL_AUDIO_CURRENT_TIME) currentTime: string = '00:00'
  @StorageLink(Constants.SL_AUDIO_TOTAL_TIME) totalTime: string = '00:00'
  @StorageLink(Constants.SL_AUDIO_PROGRESS) progress: number = 0
  @StorageLink(Constants.SL_AUDIO_PROGRESS_MAX) progressMax: number = 0

  @State imageRotate: number = 0;
  private backDisplaySyncSlow: displaySync.DisplaySync | undefined = undefined;
  private drawFrame: (value: displaySync.IntervalInfo) => void = (value: displaySync.IntervalInfo) => {
    if (this.imageRotate >= 360 ) {
      this.imageRotate = 0;
    }
    this.imageRotate += 1;
  };

  onChangeToFullscreen: () => void = () => {
  }
  onNextAudio: () => void = () => {
  }
  onPrevAudio: () => void = () => {
  }
  onPlay: () => void = () => {
  }
  onPause: () => void = () => {
  }

  animationFun() {
    if (this.playing) {
      this.backDisplaySyncSlow?.start();
    } else {
      this.backDisplaySyncSlow?.stop();
    }
  }

  aboutToAppear() {
    let range : ExpectedFrameRateRange = {
      expected: 30,
      min: 0,
      max: 30
    };

    this.backDisplaySyncSlow = displaySync.create();
    this.backDisplaySyncSlow.setExpectedFrameRateRange(range);
    this.backDisplaySyncSlow.on('frame', this.drawFrame);
  }

  aboutToDisappear(): void {
    this.backDisplaySyncSlow?.off('frame', this.drawFrame);
  }

  selectedAudioParam() {
    return this.audioParamList[this.audioListIndex] || {} as AudioParam
  }

  splitTitleText() {
    return StringUtil.splitText(this.selectedAudioParam().title, 5, 10)
  }

  splitArtistText() {
    return StringUtil.splitText(this.selectedAudioParam().artist || '', 5, 10)
  }

  build() {
    Column() {
      Divider()
        .height(1)
      Row() {
        // 封面
        ImageView({
          imageUrl: this.selectedAudioParam().coverUrl,
        })
          .height(36).width(36)
          .clip(true)
          .borderRadius(18)
          .onClick(() => {
            this.onChangeToFullscreen()
          })
          .rotate({ angle: this.imageRotate })
          .onAppear(() => {
            this.animationFun();
          })
        // 标题与艺术家
        Column() {
          Text(this.splitTitleText())
            .fontSize(12)
            .fontColor($r('app.color.text_main'))
          Text(this.splitArtistText())
            .fontSize(10)
            .fontColor($r('app.color.text_tip'))
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .margin({ left: 10 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
        // 控制区域
        Row() {
          SymbolGlyph($r('sys.symbol.backward_end_fill'))
            .glyphStyle()
            .onClick(() => {
              this.onPrevAudio()
            })
          SymbolGlyph(this.playing ? $r('sys.symbol.pause_fill') : $r('sys.symbol.play_fill'))
            .glyphStyle()
            .onClick(() => {
              if (this.playing) {
                this.onPause()
              } else {
                this.onPlay()
              }
            })
          SymbolGlyph($r('sys.symbol.forward_end_fill'))
            .glyphStyle()
            .onClick(() => {
              this.onNextAudio()
            })
        }
      }
      .padding({ left: 10, right: 10 })
      .layoutWeight(1)
      .width("100%")
      .backgroundColor($r('app.color.background_main'))
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .onClick(() => {
        this.onChangeToFullscreen()
      })
      if (this.progressMax > 0) {
        Progress({ value: this.progress, total: this.progressMax, type: ProgressType.Linear })
          .width("100%").height(2).backgroundColor($r('app.color.background_main'))
          .style({ strokeWidth: 2})
      }
    }
    .width("100%")
    .height(56)
  }
}

@Extend(SymbolGlyph)
function glyphStyle() {
  .fontSize(16)
  .fontColor([$r('app.color.text_main')])
  .margin({ left: 18})
  .clickEffect({
    scale: 0.5,
    level: ClickEffectLevel.LIGHT
  })
}
