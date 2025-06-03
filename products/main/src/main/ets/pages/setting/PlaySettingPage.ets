/**
 * 播放设置页面
 * @description:
 * @author shijianting
 * @date 2024/12/14 09:36
 */

import { PreferencesManager } from "../../utils/PreferencesManager";
import LoadingDialogView from "../../view/Dialog/LoadingDialogView";

interface menuItem {
  value: string,
  key: string,
}


@Builder
export function PlaySettingPageBuilder(name: string, param: Record<string, Object>) {
  PlaySettingPage({ param: param })
}

@Component
export struct PlaySettingPage {
  @Builder
  SettingItem(title: string, subTitle: string | undefined, icon: Resource | undefined, onCheckChange: Function = () => {
  }) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row() {
        Column() {
          Text(title)
            .fontSize(15)
            .fontColor($r('app.color.text_main'))
          if (subTitle) {
            Text(subTitle)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 5 })
          }
        }
        .width('80%')
        .alignItems(HorizontalAlign.Center)

        Toggle({ type: ToggleType.Switch })
          .margin({ left: 200, right: 10 })
          .onChange((isOn: boolean) => {
            onCheckChange(isOn)
          })
          .width('20%')
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({
        top: 10,
        bottom: 10,
        left: 10,
        right: 10
      })
    }
  }

  // 播放器设置
  @Builder
  PlayerSettingListItemGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      ListItem() {
        Text("播放器")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .padding({
            top: 10,
            bottom: 10,
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Divider()
          .width('100%')
          .height(1)
          .padding({
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Row() {
          Radio({ value: 'radio1', group: 'radioGroup' })
            .checked(this.mPlayerIndex === 0)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mPlayerIndex = 0
                this.preferencesManager?.put("playerIndex", 0)
                this.preferencesManager?.flush()
              }
            })
          Column() {
            Text('系统播放器')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
            Text(`内置播放器。如果播放中出现问题，尝试切换到其他播放器。`)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 5 })
              .width('80%')
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
      }

      ListItem() {
        Row() {
          Radio({ value: 'radio1', group: 'radioGroup' })
            .checked(this.mPlayerIndex === 1)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mPlayerIndex = 1
                this.preferencesManager?.put("playerIndex", 1)
                this.preferencesManager?.flush()
              }
            })
          Column() {
            Text('IJK播放器')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
            Text(`第三方播放器。如果播放中出现问题，尝试切换到其他播放器。`)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 5 })
              .width('80%')
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
      }

      ListItem() {
        Row() {
          Radio({ value: 'radio1', group: 'radioGroup' })
            .checked(this.mPlayerIndex === 2)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mPlayerIndex = 2
                this.preferencesManager?.put("playerIndex", 2)
                this.preferencesManager?.flush()
              }
            })
          Column() {
            Text('Wl播放器')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
            Text(`第三方播放器。`)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 5 })
              .width('80%')
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
      }
    }
  }

  // 播放速度
  @Builder
  SpeedListItemGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      ListItem() {
        Text("播放速度")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .padding({
            top: 10,
            bottom: 10,
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Divider()
          .width('100%')
          .height(1)
          .padding({
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Column() {
          Select(this.speeds)
            .selected(this.mSpeedIndex)
            .value(this.speeds[this.mSpeedIndex].value)
            .SelectStyle()
            .onSelect((index: number, text?: string | undefined) => {
              this.mSpeedIndex = index;
            })
          Text(`播放开始时的默认速度。`)
            .fontSize(12)
            .fontColor($r('app.color.text_tip'))
            .margin({ top: 10 })
        }
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
        .alignItems(HorizontalAlign.Start)
      }
    }
  }

  @Builder
  SubTitleItemGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      ListItem() {
        Text("字幕")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .padding({
            top: 10,
            bottom: 10,
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Divider()
          .width('100%')
          .height(1)
          .padding({
            left: 10,
            right: 10
          })
      }

      ListItem() {
        Row() {
          Toggle({ type: ToggleType.Switch, isOn: this.mAutoSubTitle === 1 })
            .onChange((isOn: boolean) => {
              if (isOn) {
                this.preferencesManager?.put("autoSubTitle", 1)
                this.preferencesManager?.flush()
              } else {
                this.preferencesManager?.put("autoSubTitle", 0)
                this.preferencesManager?.flush()
              }
            })
          Column() {
            Text('自动加载字幕')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
            Text(`播放时，自动加载中文字幕。（如果有的话）。当前播放器都不支持视频内挂字幕，需要使用Emby服务器的字幕转化功能，现象为字幕加载时间很长，可能会加载失败。`)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 5 })
              .width('80%')
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 10 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
      }
    }
  }

  build() {
    NavDestination() {
      RelativeContainer() {
        Column() {
          List({ space: "10vp", initialIndex: 0 }) {
            this.PlayerSettingListItemGroup()
            this.SpeedListItemGroup()
            this.SubTitleItemGroup()
          }
          .width('100%')
          .multiSelectable(true)
        }
        .padding({
          top: 10,
          bottom: 10,
        })
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        })
      }
      .height('100%')
      .width('100%')
      .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
    .title(getContext().resourceManager.getStringSync($r('app.string.play')))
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

  @Consume('navPathStack') navPathStack: NavPathStack;
  private preferencesManager?: PreferencesManager
  @Prop param: Record<string, Object> = {}
  private speeds: menuItem[] = [
    { value: '1x', key: '1f' },
    { value: '1.25x', key: '1.25f' },
    { value: '1.5x', key: '1.5f' },
    { value: '2x', key: '2f' },
  ];
  @State @Watch('watchSpeedChange') mSpeedIndex: number = 0;
  @State mPlayerIndex: number = 0; // 播放器
  @State mAutoSubTitle: number = 0; // 自动加载字幕
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  onWillAppear() {
    this.preferencesManager = new PreferencesManager(getContext())
    if (this.preferencesManager?.has("playSpeed")) {
      const speed = this.preferencesManager?.get("playSpeed", "1f") as string
      this.mSpeedIndex = this.speeds.findIndex((item) => {
        return item.key === speed
      })
    }
    // 应用的播放器初始化
    if (this.preferencesManager?.has("playerIndex")) {
      this.mPlayerIndex = this.preferencesManager?.get("playerIndex", 0) as number
    }
    // 自动加载字幕初始化
    if (this.preferencesManager?.has("autoSubTitle")) {
      this.mAutoSubTitle = this.preferencesManager?.get("autoSubTitle", 0) as number
    }
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

  watchSpeedChange() {
    this.preferencesManager?.put("playSpeed", this.speeds[this.mSpeedIndex].key)
    this.preferencesManager?.flush()
  }
}

@Extend(Select)
function SelectStyle() {
  .controlSize(ControlSize.SMALL)
  .font({ size: 12, weight: 500 })
  .fontColor($r('app.color.text_main'))
  .selectedOptionFont({ size: 12, weight: 200 })
  .optionFont({ size: 12, weight: 200 })
  .space(2)
  .arrowPosition(ArrowPosition.END)
  .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
  .optionWidth(150)
}
