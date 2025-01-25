/**
 * 媒体详情页
 * @description:
 * @author shijianting
 * @date 2025/1/22 18:57
 */

import ResponseResult from "../../../api/ResponseResult";
import UiUtils, { WindowInfo } from "../../../utils/UiUtil";
import LoadingDialogView from "../../../view/Dialog/LoadingDialogView";
import { AbsRequest } from "../api/AbsRequest";
import { AudioFile, Chapter, ItemResp } from "../model/resp/ItemResp";
import { common } from "@kit.AbilityKit";
import { window } from "@kit.ArkUI";
import { WidthHeightData } from "../../../viewmodel/common/WidthHeightData";
import { LogUtil } from "@pura/harmony-utils";
import { CoverContent } from "./component/CoverContent";
import { ChapterGroupItem } from "../model/data/ChapterGroupItem";
import { ChapterHeader } from "./component/ChapterHeader";
import { ChapterList } from "./component/ChapterList";


@Builder
export function AudioBookShelfDetailBuilder(name: string, params: Record<string, string>) {
  AudioBookShelfDetail({ params: params })
}

@Component
export struct AudioBookShelfDetail {
  build() {
    NavDestination() {
      RelativeContainer() {
        Stack() {
          Scroll() {
            Column() {
              // 封面与标题
              Column() {
                CoverContent({
                  itemId: this.itemId,
                  titleFull: this.titleFull,
                  subTitleFull: this.subTitleFull,
                  detailInfo: this.detailInfo
                })
              }
              Column() {
                if (this.detailInfo?.media?.audioFiles?.length && this.detailInfo?.media?.audioFiles?.length > 0) {
                  ChapterHeader({
                    detailInfo: this.detailInfo,
                    chapterGroup: this.chapterGroup,
                    screenMode: this.screenMode,
                    checkedGroupIndex: this.checkedGroupIndex,
                    onGroupChange: (index: number) => {
                      LogUtil.info('onGroupChange:' + index)
                      this.checkedGroupIndex = index
                    }
                  })
                }
              }
              .margin({ top: 20 })
              .alignItems(HorizontalAlign.Center)

              // 章节列表
              Column() {
                if (this.checkedChapters.length > 0) {
                  ChapterList({
                    checkedChapters: this.checkedChapters,
                    detailInfo: this.detailInfo,
                    onItemClick: (chapter: AudioFile) => {

                    }
                  })
                }
              }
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
        .width('100%')
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
        })

        Stack() {

        }
        .width('100%')
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End }
        })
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
    UiUtils.removeOrientationListener()
  }

  onShown() {

  }

  onHidden() {

  }

  initWindowEvent() {
    let context = getContext(this) as common.UIAbilityContext;
    const _windowInfo: WindowInfo = UiUtils.setOrientationListener(context, {
      onWindowOrientationChange: (windowInfo: WindowInfo) => {
        this.windowWidth = windowInfo.width
        this.windowHeight = windowInfo.height
        LogUtil.info('init  ', 'windowInfo:' + JSON.stringify(windowInfo))
      }
    })
    this.windowWidth = _windowInfo.width
    this.windowHeight = _windowInfo.height
    LogUtil.info('init  ', 'windowInfo:' + JSON.stringify(_windowInfo))
    // let win = context.windowStage.getMainWindowSync();
    // this.mWindow = win
    // this.mWindow?.on("windowSizeChange", size => {
    //   this.windowWidth = size.width
    //   this.windowHeight = size.height
    //   if (this.windowWidth > this.windowHeight) {
    //     this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
    //   } else {
    //     this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
    //   }
    // })
    // const whData: WidthHeightData = UiUtils.getWindowWH(this.mWindow)
    // this.windowWidth = whData.width
    // this.windowHeight = whData.height
    // if (this.windowWidth > this.windowHeight) {
    //   this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
    // } else {
    //   this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
    // }
  }

  async init() {
    this.loadingController.open()
    // 获取item的详细信息
    const response: ResponseResult = await this.absRequest.getItem(this.itemId)
    this.loadingController.close()
    if (response.errorCode === 0) {
      const data: ItemResp = response.data as ItemResp
      this.detailInfo = data
      // 把chapter放入audioFile对象中
      if (this.detailInfo.media && data.media && data.media?.chapters?.length && data.media?.chapters?.length > 0) {
        this.detailInfo.media.audioFiles = data.media.audioFiles?.map((ele: AudioFile, index: number) => {
          const _audioFile: AudioFile = ele
          _audioFile.chapter = data.media?.chapters ? data.media.chapters[index] : {} as Chapter
          return _audioFile
        })
      }
      this.chapterGroup = this.formatChapterGroup()
      // 默认选中第一个组
      if (this.chapterGroup.length > 0) {
        this.checkedGroupIndex = 0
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
    LogUtil.info('updateChapters', 'checkedGroupIndex:' + this.checkedGroupIndex)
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