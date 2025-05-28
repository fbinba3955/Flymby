/**
 * 添加新文件源页面
 * @description: 添加新文件源主页面，包含本地存储、网络存储、云盘存储和媒体服务器等选项
 * @author shijianting
 * @date 2025/05/28
 */

interface StorageItem {
  name: string;
  description?: string;
  icon?: Resource;
  isBeta?: boolean;
  isNew?: boolean;
  isPlan?: boolean;
  onClick?: () => void;
}

@Builder
export function AddServerHomePageBuilder(name: string, param: Record<string, Object>) {
  AddServerHomePage({ param: param })
}

@Preview
@Component
export struct AddServerHomePage {

  @Builder
  SectionHeader(title: string) {
    ListItem() {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_main'))
        .textAlign(TextAlign.Start)
        .width('100%')
        .padding({
          top: 12,
          bottom: 8,
          left: 16,
          right: 16
        })
    }
  }

  @Builder
  StorageListItem(item: StorageItem) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row() {
        // 图标
        if (item.icon) {
          Image(item.icon)
            .width(25)
            .height(25)
            .margin({ right: 12 })
        } else {
          // 使用系统图标作为默认
          SymbolGlyph($r('sys.symbol.folder'))
            .fontSize(24)
            .fontColor([$r('app.color.main')])
            .margin({ right: 12 })
            .width(25)
            .height(25)
        }

        // 文本内容
        Column() {
          Row() {
            Text(item.name)
              .fontSize(16)
              .fontColor($r('app.color.text_main'))
              .fontWeight(FontWeight.Medium)

            // Beta 标签
            if (item.isBeta) {
              Text('Beta')
                .fontSize(10)
                .fontColor($r('app.color.main'))
                .backgroundColor($r('app.color.background_main_3'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
                .margin({ left: 8 })
            }

            // New 标签
            if (item.isNew) {
              Text('新上线')
                .fontSize(10)
                .fontColor($r('app.color.main'))
                .backgroundColor($r('app.color.background_main_3'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
                .margin({ left: 8 })
            }

            // Plan 规划中标签
            if (item.isPlan) {
              Text('规划中')
                .fontSize(10)
                .fontColor($r('app.color.main'))
                .backgroundColor($r('app.color.background_main_3'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
                .margin({ left: 8 })
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          if (item.description) {
            Text(item.description)
              .fontSize(12)
              .fontColor($r('app.color.text_tip'))
              .margin({ top: 4 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
        .layoutWeight(1)

        // 箭头
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(16)
          .fontColor([$r('app.color.text_tip')])
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({
        left: 12,
        right: 12
      })
    }
    .onClick(() => {
      if (item.onClick) {
        item.onClick()
      }
    })
  }


  // 视频服务器
  @Builder
  VideoServerGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      this.SectionHeader("视频服务器")

      this.StorageListItem({
        name: "Emby",
        icon: $r("app.media.ic_emby"),
        onClick: () => {
          const params: Record<string, Object> = {
          }
          this.navPathStack?.pushPathByName('AddEmbyServerPage', params)
        }
      })

      this.StorageListItem({
        name: "Jellyfin",
        icon: $r("app.media.ic_jellyfin"),
        isPlan: true,
        onClick: () => {
          // TODO: 导航到Jellyfin配置页面
        }
      })
    }
  }

  // 音频服务器
  @Builder
  AudioServerGroup() {
    ListItemGroup({ style: ListItemGroupStyle.CARD }) {
      this.SectionHeader("音频服务器")

      this.StorageListItem({
        name: "Audiobookshelf",
        icon: $r("app.media.ic_abs"),
        isPlan: true,
        onClick: () => {
          // TODO: 导航到Audiobookshelf配置页面
        }
      })

      this.StorageListItem({
        name: "Navidrome",
        icon: $r("app.media.ic_navidrome"),
        isPlan: true,
        onClick: () => {
          // TODO: 导航到Navidrome配置页面
        }
      })
    }
  }

  build() {
    NavDestination() {
      RelativeContainer() {
        Column() {
          List({ space: 12, initialIndex: 0 }) {
            this.VideoServerGroup()
            this.AudioServerGroup()
          }
          .width('100%')
          .multiSelectable(false)
          .scrollBar(BarState.Auto)
        }
        .padding({
          top: 16,
          bottom: 16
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
    .title("添加新服务")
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
  @Prop param: Record<string, Object> = {}

  onWillAppear() {
    // 页面即将显示时的初始化逻辑
  }

  onWillDisappear() {
    // 页面即将隐藏时的清理逻辑
  }

  onShown() {
    // 页面显示完成时的逻辑
  }

  onHidden() {
    // 页面隐藏完成时的逻辑
  }
}
