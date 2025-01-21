/**
 * 控制栏组件
 * @description:
 * @author shijianting
 * @date 2024/12/16 18:40
 */
import { DateUtil } from "@pura/harmony-utils";
import StringUtil from "../../../utils/StringUtil";
import { MediaStream } from "../../../viewmodel/response/EpisodeDetailResponse";
import { AVCastPicker, AVCastPickerState } from "@kit.AVSessionKit";

@Component
export struct ControlPanelView {
  @Prop canLast: boolean = false;
  @Prop canNext: boolean = false;
  @Prop subTitleList: MediaStream[];
  @Prop currentSubTitleIndex: number;
  @Prop speed: string;
  @Prop @Watch("updateSystemTime") currentTime: number;
  @Prop totalTime: number;
  @Prop playing: boolean;
  @Prop itemName: string;
  @Prop subName: string;
  @Prop currentNetDxSpeed: string;
  @Prop loadingSubTitle: boolean;

  @Builder
  customBuilder() {
  };

  aboutToAppear(): void {
    this.updateSystemTime()
  }

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  fastForward: () => void = () => {
  };
  backForward: () => void = () => {
  };
  nextEpisode: () => void = () => {
  };
  lastEpisode: () => void = () => {
  };
  changeScreenMode: () => void = () => {
  };
  onSlideOver: (value: number) => void = () => {
  };
  onSliding: (value: number) => void = () => {
  };
  pause: () => void = () => {
  };
  play: () => void = () => {
  };
  showAndRefreshControlPanel: () => void = () => {
  };
  onSpeedChange: (speed: string) => void = () => {
  };
  onCurrentSubTitleChange: (index: number) => void = () => {
  };

  // 构建字幕选择菜单
  @Builder
  SubTitleMenuBuilder() {
    Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
      ForEach(this.subTitleList, (ele: MediaStream, index) => {
        Column() {
          Column() {
            Text(ele.DisplayTitle)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(ele.Index === this.currentSubTitleIndex ? $r('app.color.main') : $r('app.color.text_main'))
            Text(ele.Title)
              .fontSize(10)
              .fontColor(ele.Index === this.currentSubTitleIndex ? $r('app.color.main') : $r('app.color.text_tip'))
              .margin({ top: 3 })
          }
          .width('100%')
          .height(30)
          .justifyContent(FlexAlign.Center)
          .align(Alignment.Center)
          .onClick(() => {
            this.onCurrentSubTitleChange(ele.Index)
          })

          if (this.subTitleList && index != this.subTitleList.length - 1) {
            Divider().height(10).width('80%').color($r('sys.color.ohos_id_color_button_divider'))
          }
        }.padding(5).height(40)
      })
    }.width(300)
  }

  build() {
    RelativeContainer() {
      // 底部控制条
      Stack() {
        Column()
          .width("90%")
          .height("100%")
          .backgroundColor(Color.Black)
          .opacity(0.6)
          .borderRadius("10vp")
        Column() {
          Row() {
            Row() {
              if (this.subTitleList && this.subTitleList.length > 0) {
                if (this.loadingSubTitle) {
                  LoadingProgress()
                    .width(20)
                    .height(20)
                    .margin({ right: 30 })
                    .color($r('app.color.white'))
                } else {
                  SymbolGlyph($r('sys.symbol.textformat_size_square'))
                    .fontSize(20)
                    .margin({ right: 30 })
                    .fontColor([$r('app.color.white')])
                    .clickEffect({
                      scale: 0.5,
                      level: ClickEffectLevel.LIGHT
                    })
                    .bindMenu(this.SubTitleMenuBuilder())
                }
              }
              // AVCastPicker({
              //   normalColor: Color.White,
              //   onStateChange: this.onStateChange
              // })
              //   .width(20)
              //   .height(20)
              //   .margin({ right: 30 })
              //   .border({ width: 0, color: Color.White })
              Text(this.speed.replace("f", "x"))
                .fontSize(18)
                .margin({ right: 30 })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
                .fontColor($r('app.color.white'))
                .bindMenu([
                  {
                    value: '1x',
                    action: () => {
                      this.onSpeedChange('1f')
                    }
                  },
                  {
                    value: '1.25x',
                    action: () => {
                      this.onSpeedChange('1.25f')
                    }
                  },
                  {
                    value: '1.5x',
                    action: () => {
                      this.onSpeedChange('1.5f')
                    }
                  },
                  {
                    value: '2x',
                    action: () => {
                      this.onSpeedChange('2f')
                    }
                  }
                ])
              SymbolGlyph($r('sys.symbol.rotate_left'))
                .fontSize(20)
                .fontColor([$r('app.color.white')])
                .margin({ right: 0 })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
                .onClick(() => {
                  this.changeScreenMode()
                })
            }
            .alignItems(VerticalAlign.Center)
            .justifyContent(FlexAlign.End)
            .layoutWeight(1)
          }
          .width("100%")
          .padding({ left: "10vp", right: "10vp" })
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: 0 })

          Row() {
            Row() {
              if (this.canLast) {
                SymbolGlyph($r('sys.symbol.backward_end_fill'))
                  .fontSize(20)
                  .fontColor([$r('app.color.white')])
                  .margin({ right: 30 })
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.lastEpisode()
                  })
              }
              if (this.canNext) {
                SymbolGlyph($r('sys.symbol.forward_end_fill'))
                  .fontColor([$r('app.color.white')])
                  .fontSize(20)
                  .margin({ right: 30 })
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.nextEpisode()
                  })
              }
            }
            Text(StringUtil.number2time(this.currentTime))
              .fontSize("10vp")
              .fontColor($r("app.color.white"))
            Slider({
              value: this.currentTime,
              min: 0,
              max: this.totalTime,
              style: SliderStyle.OutSet
            })
              .blockColor($r('app.color.white'))// 滑块颜色
              .blockSize({ width: 5, height: 5 })// 滑块大小
              .trackColor($r('app.color.dark_gray'))// 未滑动部分颜色
              .selectedColor($r('app.color.white'))// 已滑动部分颜色
              .stepColor($r('app.color.main'))
              .stepSize(1)
              .trackThickness(5)
              .showTips(false)
              .layoutWeight(1)
              .onChange((value: number, mode: SliderChangeMode) => {
                if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) { // 滑动结束与点击
                  this.onSlideOver(value)
                } else if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) { // 滑动开始与滑动中
                  this.onSliding(value)
                }
              })
            Text(StringUtil.number2time(this.totalTime))
              .fontSize("10vp")
              .fontColor($r("app.color.white"))
          }
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Center)
        }
        .padding({ left: "20vp", right: "20vp", top: 15 })
        .width("90%")
        .height("100%")
      }
      .alignRules({
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
      })
      .height(80)
      .width("100%")
      .margin({ bottom: 10 })

      // 底部控制
      Row() {
        SymbolGlyph($r('sys.symbol.gobackward_15'))
          .fontSize(40)
          .fontColor([$r('app.color.white')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.backForward()
          })
        SymbolGlyph(this.playing ? $r('sys.symbol.pause') : $r('sys.symbol.play'))
          .fontSize(40)
          .fontColor([$r('app.color.white')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            if (this.playing) {
              this.pause()
            } else {
              this.play()
            }
          })
          .margin({ right: "25%", left: "25%" })
        SymbolGlyph($r('sys.symbol.goforward_30'))
          .fontSize(40)
          .fontColor([$r('app.color.white')])
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.fastForward()
          })
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
        bias: { vertical: 0.5 }
      })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(100)
      .width("70%")

      // 左上角
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize(20)
          .fontColor([$r('app.color.white')])
          .width(20)
          .height(20)
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.itemName)
            .constraintSize({maxWidth: "70%"})
            .fontSize(13)
            .fontColor($r('app.color.white'))
            .margin({ left: 10 })
          if (this.subName) {
            Text(this.subName)
              .constraintSize({maxWidth: "70%"})
              .fontSize(11)
              .fontColor($r('app.color.white_gray'))
              .margin({ left: 10, top: 3 })
          }
        }
        .alignItems(HorizontalAlign.Start)
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
      })
      .margin({ top: 30, left: 20 })
      .padding({ left: 10, top: 10, right: 10, bottom: 10 })
      .backgroundColor($r('app.color.black'))
      .borderRadius("10vp")
      .opacity(0.6)

      // 右上角信息显示
      Row() {
        // 实时网速
        Row() {
          SymbolGlyph($r('sys.symbol.network_acceleration'))
            .fontSize(10)
            .fontColor([$r('app.color.white')])
          Text(this.currentNetDxSpeed)
            .fontSize("10vp")
            .fontColor($r('app.color.white'))
            .margin({ left: 3 })
        }
        .margin({right: 10})
        .justifyContent(FlexAlign.End)
        // 当前时间
        Row() {
          Text(this.systemTime)
            .fontSize("10vp")
            .fontColor($r("app.color.white"))
        }
        .justifyContent(FlexAlign.End)
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding(10)
      .margin({ top: 30, right: 20 })
      .backgroundColor($r('app.color.black'))
      .borderRadius("10vp")
      .opacity(0.6)
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
      })

    }.width("100%").height("100%")
    .onClick(() => {
      this.showAndRefreshControlPanel()
    })
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  @State systemTime: string = "";

  // 应用可以通过onStateChange接口监听组件显示/消失状态，当组件显示时建议不要销毁AVCastPicker的显示；当组件消失时，再根据业务隐藏AVCastPicker。
  private onStateChange(state: AVCastPickerState) {
    if (state == AVCastPickerState.STATE_APPEARING) {
      console.log('The picker starts showing.');
    } else if (state == AVCastPickerState.STATE_DISAPPEARING) {
      console.log('The picker finishes presenting.');
    }
  }

  updateSystemTime() {
    this.systemTime = DateUtil.getTodayStr("HH:mm");
  }
}