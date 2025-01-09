import { ServerInfoData } from "../../../viewmodel/ServerInfoData"
import { Common } from '../../../api/Common';
import { AudioBookShelfLoginInfo } from "../../audiobookshelf/model/AudioBookShelfLoginInfo";

@Component
export struct AbsServerListView {

  @Builder
  customBuilder() {
  };

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;

  onSelectServer: (serverInfo: AudioBookShelfLoginInfo) => void = () => {
  };
  onDeleteServer: (serverInfo: AudioBookShelfLoginInfo) => void = () => {
  };

  @Prop serverList: AudioBookShelfLoginInfo[] = []

  @Builder
  ServerListItem(serverInfo: AudioBookShelfLoginInfo, icon: Resource = $r('app.media.ic_emby'), onClick: Function = () => {
  }) {
    ListItem({ style: ListItemStyle.CARD }) {
      Row() {
        Image(icon)
          .width('30vp')
          .height('30vp')
          .margin({ right: '10vp' })
        Column() {
          Text('audio book shelf - ' + serverInfo.remark)
            .width("100%")
            .textAlign(TextAlign.Start)
            .margin({ bottom: "8vp" })
            .fontColor($r('app.color.text_main'))
            .fontSize("15fp")
          Text(serverInfo.userName + ' - ' + serverInfo.baseUrl)
            .width("100%")
            .textAlign(TextAlign.Start)
            .fontColor($r('app.color.text_tip'))
            .fontSize("12fp")
        }
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding({ right: "5vp", left: "5vp" })
    }
    .transition({ type: TransitionType.Delete, opacity: 0 })
    .swipeAction({
      end: {
        builder: () => {
          this.itemEnd(serverInfo)
        },
        onAction: () => {
          animateTo({ duration: 1000 }, () => {
            // let index = this.serverList.indexOf(serverInfo)
            // this.serverList.splice(index, 1)
          })
        },
        actionAreaDistance: 0,
        onEnterActionArea: () => {

        },
        onExitActionArea: () => {

        }
      }
    })
    .height('65vp')
    .onClick(event => onClick())
  }

  @Builder
  itemEnd(serverInfoData: AudioBookShelfLoginInfo) {
    Row() {
      SymbolGlyph($r('sys.symbol.trash_fill'))
        .fontSize("28fp")
        .fontColor([Color.Red])
        .onClick(() => {
          this.onDeleteServer(serverInfoData)
        })
    }.padding("4vp").justifyContent(FlexAlign.SpaceEvenly)
  }

  build() {
    Column() {
      List({ space: "10vp", initialIndex: 0 }) {
        ForEach(this.serverList, (item: AudioBookShelfLoginInfo, index: number) => {
          this.ServerListItem(item, $r('app.media.ic_abs'), () => {
            this.onSelectServer(item)
          })
        })
      }
      .width('100%')
      .multiSelectable(true)
    }
    .padding({
      right: '10vp',
      left: '10vp',
      top: '5vp',
      bottom: '5vp'
    })
  }

}