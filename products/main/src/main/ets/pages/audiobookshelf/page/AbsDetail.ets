/**
 * 媒体详情页
 * @description:
 * @author shijianting
 * @date 2025/1/22 18:57
 */

import ResponseResult from "../../../api/ResponseResult";
import UiUtils from "../../../utils/UiUtil";
import LoadingDialogView from "../../../view/Dialog/LoadingDialogView";
import ImageView from "../../../view/ImageView";
import { AbsRequest } from "../api/AbsRequest";
import { AudioFile, Chapter, ItemResp } from "../model/resp/ItemResp";
import { common } from "@kit.AbilityKit";
import { window } from "@kit.ArkUI";
import { WidthHeightData } from "../../../viewmodel/common/WidthHeightData";
import { DialogUtil, LogUtil } from "@pura/harmony-utils";

interface ChapterGroupItem {
  label: string
  start: number
  end: number
}


@Builder
export function AudioBookShelfDetailBuilder(name: string, params: Record<string, string>) {
  AudioBookShelfDetail({ params: params })
}

@Component
export struct AudioBookShelfDetail {
  build() {
    NavDestination() {
      RelativeContainer() {
        Scroll() {
          Column() {
            Column() {
              ImageView({ imageUrl: AbsRequest.createCoverUrl(this.itemId || '') })
                .width(300)
                .height(300)
            }
            .alignRules({
              'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
              'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
              'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
            })
            .margin({ top: 10 })
            .id('column_cover')

            this.buildContentView()
            Column() {
              if (this.detailInfo?.media?.chapters?.length && this.detailInfo?.media?.chapters?.length > 0) {
                this.buildChaptersView()
              }
            }
            .alignRules({
              'top': { 'anchor': 'column_info', 'align': VerticalAlign.Bottom },
              'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
              'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
            })
            .margin({ top: 20 })
            .alignItems(HorizontalAlign.Center)
            .id('column_chapters')

            // 章节列表
            Column() {
              if (this.checkedChapters.length > 0) {
                this.buildChapterList()
              }
            }
            .alignRules({
              'top': { 'anchor': 'column_chapters', 'align': VerticalAlign.Bottom },
              'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
              'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
            })
            .margin({ top: 5 })
            .padding({
              top: 5,
              bottom: 5
            })

          }
          .width("100%")
          .margin({ bottom: 100 })
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
      }
      .height('100%')
      .width('100%')
    }
    .title(
      { main: this.title, sub: this.subTitle })
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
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

  @Builder
  buildContentView() {
    Column() {
      Text(this.titleFull)
        .fontWeight(FontWeight.Bold)
        .fontSize(24)
        .maxLines(2)
      Text(this.subTitleFull)
        .fontSize(16)
        .maxLines(2)
        .margin({ top: 10 })
      Text(this.detailInfo?.media?.metadata?.description || '')
        .fontSize(14)
        .maxLines(4)
        .width(300)
        .fontColor($r('app.color.text_tip'))
        .margin({ top: 10 })
        .onClick(() => {
          DialogUtil.showConfirmDialog({
            title: "简介",
            message: this.detailInfo?.media?.metadata?.description || '',
            confirm: "确定",
            onAction: () => {

            }
          })
        })
    }
    .width(350)
    .alignRules({
      'top': { 'anchor': 'column_cover', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
      'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
    })
    .id('column_info')
    .margin({ top: 20 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildChaptersView() {
    Column() {
      Row() {
        Row() {
          Text($r('app.string.chapter'))
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
        }
        .flexGrow(1)

        Text("共" + this.detailInfo?.media?.chapters?.length + '章')
          .fontSize(14)
      }
      .padding({
        top: 10,
        left: 10,
        right: 10
      })
      .width("100%")
      .alignItems(VerticalAlign.Bottom)
      .justifyContent(FlexAlign.Start)

      // 章节组
      Column() {
        if (this.screenMode === window.Orientation.USER_ROTATION_LANDSCAPE) {
          Grid() {
            ForEach(this.chapterGroup, (group: ChapterGroupItem, index) => {
              GridItem() {
                Button(group.label, { type: ButtonType.Capsule, stateEffect: false })
                  .fontColor($r('app.color.text_main'))
                  .fontWeight(this.checkedGroupIndex === index ? FontWeight.Bold : FontWeight.Normal)
                  .borderWidth(this.checkedGroupIndex === index ? 1 : 0)
                  .borderColor($r('app.color.text_main'))
                  .fontSize(10)
                  .backgroundColor($r('app.color.background_main'))
                  .height(25)
                  .onClick(() => {
                    if (this.checkedGroupIndex === index) {
                      return
                    }
                    this.checkedGroupIndex = index
                  })
              }
            })
          }
          .width('100%')
          .padding({ right: 5, left: 5 })
          .columnsTemplate('repeat(auto-fit, 70)')
          .columnsGap(10)
          .rowsGap(10)
        } else {
          Scroll() {
            Row() {
              ForEach(this.chapterGroup, (group: ChapterGroupItem, index) => {
                Button(group.label, { type: ButtonType.Capsule, stateEffect: false })
                  .fontColor($r('app.color.text_main'))
                  .fontWeight(this.checkedGroupIndex === index ? FontWeight.Bold : FontWeight.Normal)
                  .borderWidth(this.checkedGroupIndex === index ? 1 : 0)
                  .borderColor($r('app.color.text_main'))
                  .fontSize(10)
                  .backgroundColor($r('app.color.background_main'))
                  .height(25)
                  .margin({ right: 5 })
                  .onClick(() => {
                    if (this.checkedGroupIndex === index) {
                      return
                    }
                    this.checkedGroupIndex = index
                  })
              })
            }
            .padding({
              right: 10,
              left: 10,
              top: 5,
              bottom: 5
            })
            .alignItems(VerticalAlign.Center)
            .justifyContent(FlexAlign.Start)
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
        }
      }
      .width("100%")
      .padding({
        top: 5,
        bottom: 5
      })
    }
    .borderRadius(5)
    .backgroundColor($r('app.color.background_tip'))
    .flexGrow(1)
    .margin({ left: 10, right: 10 })
  }

  @Builder
  buildChapterList() {
    List({ space: "10vp", initialIndex: 0 }) {
      ListItemGroup({ style: ListItemGroupStyle.CARD }) {
        ForEach(this.checkedChapters, (chapter: AudioFile, index) => {
          ListItem({ style: ListItemStyle.CARD }) {
            Column() {
              Row() {
                Text((chapter?.index || 0) + "")
                  .fontSize(11)
                  .fontColor($r('app.color.text_main'))
                  .padding({ left: 5, right: 5 })
                  .margin({ right: 10 })
                  .maxLines(2)
                Text(this.detailInfo?.media?.chapters?.[(chapter?.index || 1) - 1]?.title || '')
                  .fontSize(11)
                  .fontColor($r('app.color.text_main'))
                  .maxLines(2)
                  .layoutWeight(1)
              }
              .alignItems(VerticalAlign.Center)
              .justifyContent(FlexAlign.Start)
              .width("100%")
              .layoutWeight(1)
              Divider()
                .height(1)
                .color($r('app.color.divide'))
            }
            .width("100%")
          }
          .height(40)
        })
      }
    }
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  params?: Record<string, string>
  @State title: string = 'AudioBookShelf';
  @State detailInfo: ItemResp | undefined = undefined
  @State titleFull: string = ''
  @State subTitle: string = ''
  @State subTitleFull: string = ''
  @State chapterDetailShow: boolean = false
  @State chapterGroup: ChapterGroupItem[] = []
  @State @Watch("updateChapters") checkedGroupIndex: number = -1 // 选中的章节组索引
  @State checkedChapters: AudioFile[] = [] // 选中的章节
  itemId: string = ''
  mWindow: window.Window | undefined = undefined
  @State windowWidth: number = 0
  windowHeight: number = 0
  // 页面相关
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  absRequest: AbsRequest = new AbsRequest()
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  onWillAppear() {
    this.itemId = (this.params && this.params['itemId']) || ''
    this.initWindowEvent()
    this.init()
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

  initWindowEvent() {
    let context = getContext(this) as common.UIAbilityContext;
    let win = context.windowStage.getMainWindowSync();
    this.mWindow = win
    this.mWindow?.on("windowSizeChange", size => {
      this.windowWidth = size.width
      this.windowHeight = size.height
      if (this.windowWidth > this.windowHeight) {
        this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
      } else {
        this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
      }
    })
    const whData: WidthHeightData = UiUtils.getWindowWH(this.mWindow)
    this.windowWidth = whData.width
    this.windowHeight = whData.height
    if (this.windowWidth > this.windowHeight) {
      this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
    } else {
      this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
    }
  }

  async init() {
    this.loadingController.open()
    // 获取item的详细信息
    const response: ResponseResult = await this.absRequest.getItem(this.itemId)
    this.loadingController.close()
    if (response.errorCode === 0) {
      const data: ItemResp = response.data as ItemResp
      this.detailInfo = data
      this.chapterGroup = this.formatChapterGroup()
      // 默认选中第一个组
      if (this.chapterGroup.length > 0) {
        this.checkedGroupIndex === 0
      }
      this.titleFull = data.media?.metadata?.title || ''
      // 截断_title,超过20个字符的部分用...代替
      if (this.titleFull.length > 20) {
        this.title = this.titleFull.substring(0, 20) + '...'
      } else {
        this.title = this.titleFull
      }
      this.subTitleFull = data.media?.metadata?.authors?.map(ele => ele.name).join() || '作者：未知'
      // 截断subTitle,超过20个字符的部分用...代替
      if (this.subTitle.length > 20) {
        this.subTitle = this.subTitle.substring(0, 20) + '...'
      } else {
        this.subTitle = this.subTitleFull
      }
    } else {
      UiUtils.toast('获取item信息失败:' + response.errorMsg)
    }
  }

  updateChapters() {
    const checkedGroup = this.chapterGroup[this.checkedGroupIndex]
    // 获取其中的开始与结束index
    const start = checkedGroup.start
    const end = checkedGroup.end
    // 所有章节中找到对应的章节
    this.checkedChapters = this.detailInfo?.media?.audioFiles?.filter((ele, idx) => {
      return ele.index && (ele.index >= start && ele.index <= end)
    }) || []
  }

  // 格式化章节分组数据
  formatChapterGroup(): ChapterGroupItem[] {
    if (!this.detailInfo?.media?.audioFiles?.length || this.detailInfo?.media?.audioFiles?.length === 0) {
      return []
    } else {
      // 把audioFiles按照index分组，每50个一组，并生成格式为1-50这样的标签文本
      let group: ChapterGroupItem[] = []
      let index = 1
      let groupStr = ''
      this.detailInfo?.media?.audioFiles?.forEach((ele, i) => {
        if (i % 50 === 0) {
          if (groupStr.length > 0) {
            group.push({
              label: groupStr,
              start: index - 50,
              end: index - 1
            })
          }
          groupStr = ''
          groupStr += index + '-' + (index + 49)
          index += 50
        }
      })
      if (groupStr.length > 0) {
        group.push({
          label: groupStr,
          start: index - 50,
          end: index - 1
        })
      }
      return group
    }
  }
}