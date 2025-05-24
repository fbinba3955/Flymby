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
import { Logger } from "@ohos/common";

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

  @State showControlPanel: boolean = false
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时

  // 手势相关
  gestureStartX: number = 0
  controlPanelShowEventId: number | undefined = undefined
  
  // 滑动进度相关
  @State isSliding: boolean = false // 是否正在滑动
  @State slidingTime: number = 0 // 滑动时的临时时间
  originalTime: number = 0 // 滑动开始时的原始时间

  @Builder
  customBuilder() {
  };

  aboutToAppear(): void {
    this.updateSystemTime()
  }

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  fastForward: (value: number) => void = () => {
  };
  backForward: (value: number) => void = () => {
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
  onSpeedChange: (speed: string) => void = () => {
  };
  onCurrentSubTitleChange: (index: number) => void = () => {
  };

  // 展示控制面板或者刷新控制面板
  showAndRefreshControlPanel() {
    this.controlPanelShowCountDownTime = 8
    Logger.info("showAndRefreshControlPanel")
    clearTimeout(this.controlPanelShowEventId)
    if (this.showControlPanel) {
      this.showControlPanel = false
    } else {
      this.showControlPanel = true
      this.controlPanelShowEventId = setInterval(() => {
        this.controlPanelShowCountDownTime -= 1
        if (this.controlPanelShowCountDownTime <= 0) {
          this.controlPanelShowCountDownTime = 0
          this.showControlPanel = false
          clearInterval(this.controlPanelShowEventId)
          this.controlPanelShowEventId = undefined
        }
      }, 1000)
    }
  }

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
    Stack() {

      // 盖板
      // 响应点击 - 展示控制面板
      // 响应滑动 - 滑动进度条
      Stack()
        .width("100%")
        .height("100%")
        .onClick(() => {
          this.showAndRefreshControlPanel()
        })
        .gesture(
          PanGesture({ fingers: 1, direction: PanDirection.Horizontal, distance: 20 })
            .onActionStart((event: GestureEvent) => {
              // 记录手势开始位置和时间
              this.gestureStartX = event.fingerList[0].globalX
              this.originalTime = this.currentTime
              this.slidingTime = this.currentTime
              this.isSliding = true
            })
            .onActionUpdate((event: GestureEvent) => {
              // 实时计算滑动距离并更新临时进度
              const currentX = event.fingerList[0].globalX
              const deltaX = currentX - this.gestureStartX
              
              // 根据滑动距离计算时间偏移量，根据总时长调整灵敏度
              const screenWidth = 400 // 估算屏幕宽度，实际可通过设备信息获取
              
              // 防止totalTime为0导致的除零错误
              if (this.totalTime <= 0) {
                return
              }
              
              const sensitivity = this.totalTime / screenWidth // 动态调整灵敏度
              const timeOffset = deltaX * sensitivity * 0.3 // 降低灵敏度倍数
              let newTime = this.originalTime + timeOffset
              
              // 限制在有效范围内，但留出一些缓冲空间避免边界问题
              newTime = Math.max(0.1, Math.min(newTime, this.totalTime - 0.1))
              this.slidingTime = newTime
              
              Logger.info(`滑动更新: deltaX=${deltaX}, timeOffset=${timeOffset}, newTime=${newTime}`)
            })
            .onActionEnd((event: GestureEvent) => {
              // 计算最终滑动距离
              const endX = event.fingerList[0].globalX
              const deltaX = endX - this.gestureStartX

              this.isSliding = false
              
              Logger.info(`滑动结束: deltaX=${deltaX}, slidingTime=${this.slidingTime}`)
              
              // 只要有滑动就执行进度重新定位，不限制最小距离
              if (deltaX !== 0) {
                // 确保slidingTime在有效范围内
                const finalTime = Math.max(0, Math.min(this.slidingTime, this.totalTime))
                Logger.info(`执行时间跳转: ${finalTime}`)
                // 执行实际的时间跳转
                this.onSlideOver(finalTime)
              } else {
                // 没有滑动，保持原始时间
                Logger.info(`没有滑动，保持原始时间: ${this.originalTime}`)
                this.slidingTime = this.originalTime
              }
            })
            .onActionCancel(() => {
              // 手势被取消，恢复原始状态
              this.isSliding = false
              this.slidingTime = this.originalTime
            })
        )
      // 控制面板
      if (this.showControlPanel) {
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
                Text(StringUtil.number2time(this.isSliding ? this.slidingTime : this.currentTime))
                  .fontSize("10vp")
                  .fontColor(this.isSliding ? $r('app.color.main') : $r("app.color.white"))
                Slider({
                  value: this.isSliding ? this.slidingTime : this.currentTime,
                  min: 0,
                  max: this.totalTime,
                  style: SliderStyle.OutSet
                })
                  .blockColor(this.isSliding ? $r('app.color.main') : $r('app.color.white'))// 滑块颜色
                  .blockSize({ width: 5, height: 5 })// 滑块大小
                  .trackColor($r('app.color.dark_gray'))// 未滑动部分颜色
                  .selectedColor(this.isSliding ? $r('app.color.main') : $r('app.color.white'))// 已滑动部分颜色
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
                this.backForward(-1)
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
                this.fastForward(-1)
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
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })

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
      
      // 滑动进度条
      if (this.isSliding) {
        Column() {
          // 进度条
          Stack() {
            // 背景条
            Row()
              .width('100%')
              .height(4)
              .backgroundColor(Color.White)
              .opacity(0.3)
              .borderRadius(2)
            
            // 进度条
            Row()
              .width(`${(this.slidingTime / this.totalTime * 100)}%`)
              .height(4)
              .backgroundColor($r('app.color.main'))
              .borderRadius(2)
          }
          .width('100%')
          .alignContent(Alignment.Start)
          
          // 时间信息
          Row() {
            Text(StringUtil.number2time(this.slidingTime))
              .fontSize(14)
              .fontColor($r('app.color.white'))
              .fontWeight(FontWeight.Bold)
            Text(` / ${StringUtil.number2time(this.totalTime)}`)
              .fontSize(12)
              .fontColor($r('app.color.white_gray'))
            Blank()
            Text(`${this.slidingTime > this.originalTime ? '+' : '-'}${StringUtil.number2time(Math.abs(this.slidingTime - this.originalTime))}`)
              .fontSize(12)
              .fontColor($r('app.color.white'))
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ top: 8 })
        }
        .padding({ left: 20, right: 20, top: 15, bottom: 20 })
        .backgroundColor($r('app.color.black'))
        .opacity(0.8)
        .width('100%')
        .position({ x: 0, y: '100%' })
        .translate({ x: 0, y: '-100%' })
      }
    }
    .width("100%")
    .height("100%")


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
