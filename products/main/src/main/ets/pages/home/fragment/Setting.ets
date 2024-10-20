import { AlertDialog } from '@kit.ArkUI'
import UiUtil from '../../../utils/UiUtil';

interface ArrObject {
  style: number;
  itemStyles: number[];
}

@Component
struct Setting {

  @Consume('navPathStack') navPathStack: NavPathStack
  @State isHorizontal: boolean = false

  contentDialog: CustomDialogController = new CustomDialogController({
    builder: AlertDialog({
      primaryTitle: '这是一个Emby视频播放器',
      content: 'Emby 是一款媒体服务器和媒体中心应用程序，允许用户将他们的媒体文件（如电影、电视节目、音乐等）存储在一个地方，并通过各种设备进行访问和播放。',
      secondaryButton: {
        value: '确认',
        role: ButtonRole.NORMAL,
        action: () => {

        }
      },
    }),
  });

  aboutToAppear(): void {
    this.isHorizontal = UiUtil.isHorizontal(getContext())
  }

  @Builder
  SettingListItem(title: string, icon: Resource, onClick: Function = () => {}) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row(){
        SymbolGlyph(icon)
          .fontColor(['#007DFF'])
          .fontSize(18)
          .margin({right: '8vp'})
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_COLOR)
        Text(title)
          .width("100%")
          .textAlign(TextAlign.Start)
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding({right: "5vp", left: "5vp"})
    }
    .onClick(event => onClick())
  }

  build() {
    Column(){
      Column(){
        if (this.isHorizontal) {
          Image($r('app.media.ic_mine_circle'))
            .padding("20vp")
            .width("25%")
        } else {
          Image($r('app.media.ic_mine_circle'))
            .padding("20vp")
            .height("55%")
        }
      }
      .width("100%")

      List({ space: "10vp", initialIndex: 0 }) {
        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
          this.SettingListItem('通用', $r('sys.symbol.rectangle_on_rectangle', () => {}))
          this.SettingListItem('下载', $r('sys.symbol.download'))
          this.SettingListItem('显示', $r('sys.symbol.sun_max'))
        }
        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
          this.SettingListItem('分享', $r('sys.symbol.share'), () => {
            const params: Record<string, Object> = {
              "url": "www.wzhi.top",
            }
            this.navPathStack?.pushPathByName('WebViewPage', params)
          })
          this.SettingListItem('关于', $r('sys.symbol.info_circle'), () => {
            this.contentDialog.open();
          })
        }
      }
      .width('100%')
      .multiSelectable(true)
    }
    .width('100%')
    .height('100%')
  }
}

export default Setting;
