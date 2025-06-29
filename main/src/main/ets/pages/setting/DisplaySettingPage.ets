/**
 * 显示设置页面
 * @description:
 * @author shijianting
 * @date 2025/01/15
 */

import LoadingDialogView from "../../view/Dialog/LoadingDialogView";
import { ConfigurationConstant } from "@kit.AbilityKit";
import { PreferencesManager } from "@ohos/common/src/main/ets/utils/PreferencesManager";


@Builder
export function DisplaySettingPageBuilder(name: string, param: Record<string, Object>) {
  DisplaySettingPage({ param: param })
}

@Component
export struct DisplaySettingPage {

  // 播放器设置
  @Builder
  DisplayModeListItemGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      ListItem() {
        Text("颜色模式")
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
            .checked(this.mDisplayIndex === ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mDisplayIndex = ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
                this.preferencesManager?.put("displayIndex", ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
                this.preferencesManager?.flush()
                getContext(this).getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
              }
            })
          Column() {
            Text('浅色')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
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
            .checked(this.mDisplayIndex === ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mDisplayIndex = ConfigurationConstant.ColorMode.COLOR_MODE_DARK
                this.preferencesManager?.put("displayIndex", ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
                this.preferencesManager?.flush()
                getContext(this).getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
              }
            })
          Column() {
            Text('深色')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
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
            .checked(this.mDisplayIndex === ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
            .margin({ right: 10 })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.mDisplayIndex = ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET
                this.preferencesManager?.put("displayIndex", ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
                this.preferencesManager?.flush()
                getContext(this).getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
              }
            })
          Column() {
            Text('跟随系统')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_main'))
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

  build() {
    NavDestination() {
      RelativeContainer() {
        Column() {
          List({ space: "10vp", initialIndex: 0 }) {
            this.DisplayModeListItemGroup()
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
    .title(getContext().resourceManager.getStringSync($r('app.string.display')))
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
  @State mDisplayIndex: number = ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT;
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  onWillAppear() {
    this.preferencesManager = new PreferencesManager(getContext())
    if (this.preferencesManager?.has("displayIndex")) {
      this.mDisplayIndex = this.preferencesManager?.get("displayIndex", ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT) as number
    }
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }
}
