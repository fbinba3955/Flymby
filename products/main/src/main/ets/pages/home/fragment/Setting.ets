import { AlertDialog } from '@kit.ArkUI'
import BuildProfile from 'BuildProfile';
import { Common } from '../../../api/Common';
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

  @Builder
  SettingListItem(title: string, icon: Resource, onClick: Function = () => {}) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row(){
        SymbolGlyph(icon)
          .fontColor([$r('app.color.main'), $r('app.color.text_main')])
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
        Image($r('app.media.app_icon'))
          .padding("20vp")
          .height(200)
          .borderRadius(10)
      }
      .width("100%")
      .margin({bottom: 20})

      Text($r('app.string.description'))
        .fontSize(14)
        .fontColor($r('app.color.text_main'))
        .margin({bottom: 20})

      List({ space: "10vp", initialIndex: 0 }) {

        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
          this.SettingListItem(getContext().resourceManager.getStringSync($r('app.string.collection')), $r('sys.symbol.heart'), () => {
            const params: Record<string, Object> = {}
            this.navPathStack?.pushPathByName('MyFavoritePage', params)
          })
        }
        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
          this.SettingListItem(getContext().resourceManager.getStringSync($r('app.string.play')), $r('sys.symbol.play_round_rectangle'), () => {
            const params: Record<string, Object> = {}
            this.navPathStack?.pushPathByName('PlaySettingPage', params)
          })
          this.SettingListItem(getContext().resourceManager.getStringSync($r('app.string.display')), $r('sys.symbol.circle_lefthalf_inset_filled'), () => {
            const params: Record<string, Object> = {}
            this.navPathStack?.pushPathByName('DisplaySettingPage', params)
          })
        }
        ListItemGroup({ style: ListItemGroupStyle.CARD }) {
          // this.SettingListItem('博客', $r('sys.symbol.share'), () => {
          //   const params: Record<string, Object> = {
          //     "url": "www.wzhi.top",
          //   }
          //   this.navPathStack?.pushPathByName('WebViewPage', params)
          // })
          this.SettingListItem('隐私协议', $r('sys.symbol.private_browsing_mode'), () => {
            const params: Record<string, Object> = {
              "url": "https://www.wzhi.top/privacy/",
            }
            this.navPathStack?.pushPathByName('WebViewPage', params)
          })
          this.SettingListItem('关于', $r('sys.symbol.info_circle'), () => {
            const params: Record<string, Object> = {
              "url": Common.baseUrl + "/htmls/about_app.html",
            }
            this.navPathStack?.pushPathByName('WebViewPage', params)
          })
          // if (BuildProfile.DEBUG) {
          //   this.SettingListItem('测试页面', $r('sys.symbol.tip_fit_test'), () => {
          //     this.navPathStack?.pushPathByName('AudioBookShelfHome', null)
          //   })
          // }
        }
      }
      .width('100%')
      .multiSelectable(true)
    }
    .padding({top: 50})
    .width('100%')
    .height('100%')
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}

export default Setting;
