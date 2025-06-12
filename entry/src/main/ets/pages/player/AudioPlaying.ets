import Constants from "../../constants/Constants"
import { AudioParam } from "../../viewmodel/common/AudioParam"
import ImageView from "../../view/ImageView"
import UiUtils, { WindowInfo } from "../../utils/UiUtil"
import { AudioMediaService } from "./AudioMediaService"
import { LogUtil } from "@pura/harmony-utils"

@Builder
export function AudioPlayingBuilder(name: string) {
  AudioPlaying()
}

@Component
export struct AudioPlaying {

  build() {
    NavDestination() {
      Column() {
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
        Text(this.selectedAudioParam().title)
          .fontSize(20)
          .fontColor($r('app.color.text_main'))
          .margin(20)
          .maxLines(2)
        // 上一曲 播放/暂停 下一曲
        Row() {
          Image($r('app.media.ic_public_forward'))
            .controlImageBuilder()
            .width($r('app.float.control_width'))
            .onClick(() => {
              AudioMediaService.getInstance().playPrevious();
            })
          Image(this.playing ? $r('app.media.ic_public_play') :  $r('app.media.ic_public_pause'))
            .controlImageBuilder()
            .width($r('app.float.image_play_width'))
            .margin({ left: 40, right: 40 })
            .onClick(() => {
              if (this.playing) {
                AudioMediaService.getInstance().pause();
              } else {
                if (AudioMediaService.getInstance().getFirst()) {
                  AudioMediaService.getInstance().loadAssent(0);
                } else {
                  AudioMediaService.getInstance().play();
                }
              }
            })
          Image($r('app.media.ic_public_next'))
            .controlImageBuilder()
            .width($r('app.float.control_width'))
            .onClick(() => {
              AudioMediaService.getInstance().playNextAuto(true);
            })
        }
        .width("100%")
        .justifyContent(FlexAlign.Center)
        .padding({
          left: $r('app.float.control_padding'),
          right: $r('app.float.control_padding')
        })
        // 进度条
        Row() {
          Text(this.currentTime)
            .fontSize("12vp")
            .fontColor($r("app.color.white"))
            .margin({ right: 10 })
          Slider({
            value: this.progress,
            min: 0,
            max: this.progressMax,
            style: SliderStyle.OutSet
          })
            .blockColor($r('app.color.white'))// 滑块颜色
            .blockSize({ width: 8, height: 8 })// 滑块大小
            .trackColor($r('app.color.dark_gray'))// 未滑动部分颜色
            .selectedColor($r('app.color.white'))// 已滑动部分颜色
            .stepColor($r('app.color.main'))
            .stepSize(1)
            .trackThickness(8)
            .showTips(false)
            .layoutWeight(1)
            .onChange((value: number, mode: SliderChangeMode) => {
              if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) { // 滑动结束与点击
                // this.onSlideOver(value)
                LogUtil.info('seek', value + "", mode.toString());
                this.audioMediaService?.seek(value)
              } else if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) { // 滑动开始与滑动中
                // this.onSliding(value)
              }
            })
          Text(this.totalTime)
            .fontSize("12vp")
            .fontColor($r("app.color.white"))
            .margin({ left: 10 })
        }
        .margin({ left: 20, right: 20, top: 20 })
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .height("100%")
      .width("100%")
    }
    .hideTitleBar(false)
    .title(this.selectedAudioParam().collection || "音频播放")
    .backgroundImage($r('app.media.bg_audio_player'))
    .backgroundImageSize(ImageSize.Cover)
    .backgroundBlurStyle(BlurStyle.Thin, { colorMode: ThemeColorMode.SYSTEM, adaptiveColor: AdaptiveColor.DEFAULT, scale: 1.0 })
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



  audioMediaService: AudioMediaService | undefined = undefined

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
    this.audioMediaService = AudioMediaService.getInstance()
    this.windowInfo = UiUtils.setOrientationListener(getContext(this), (windowInfo: WindowInfo) => {
      this.windowInfo = windowInfo
    })

  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  @StorageLink(Constants.SL_AUDIO_PARAM_LIST) audioParamList: AudioParam[] = [] // 播放列表
  @StorageLink(Constants.SL_AUDIO_LIST_INDEX) audioListIndex: number = 0
  @StorageLink(Constants.SL_AUDIO_PLAYING) playing: boolean = false

  @StorageLink(Constants.SL_AUDIO_CURRENT_TIME) currentTime: string = '00:00'
  @StorageLink(Constants.SL_AUDIO_TOTAL_TIME) totalTime: string = '00:00'
  @StorageLink(Constants.SL_AUDIO_PROGRESS) progress: number = 0
  @StorageLink(Constants.SL_AUDIO_PROGRESS_MAX) progressMax: number = 0

  @State windowInfo: WindowInfo | undefined = undefined

  selectedAudioParam() {
    const item = this.audioParamList[this.audioListIndex] || {} as AudioParam
    LogUtil.info('selectedAudioParam', JSON.stringify(item))
    return this.audioParamList[this.audioListIndex] || {} as AudioParam
  }

}

@Extend(Image)
function controlImageBuilder() {
  .aspectRatio(1)
  .opacity(0.86)
  .objectFit(ImageFit.Contain)
}