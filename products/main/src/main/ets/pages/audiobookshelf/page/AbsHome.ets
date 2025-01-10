/**
 * AudioBookShelf首页
 * @description:
 * @author shijianting
 * @date 2025/1/8 17:13
 */

import { Logger } from "@ohos/common";
import { AbsRequest } from "../api/AbsRequest";
import { AbsCommon } from "../AbsCommon";
import { AudioBookShelfLoginInfo } from "../model/AudioBookShelfLoginInfo";
import ResponseResult from "../../../api/ResponseResult";
import { LibraryModel } from "../model/data/LibraryModel";
import { LibrariesListResp } from "../model/resp/LibrariesListResp";
import { SymbolGlyphModifier } from "@kit.ArkUI";
import { LibraryItemsResp } from "../model/resp/LibraryItemsResp";
import LoadingDialogView from "../../../view/Dialog/LoadingDialogView";
import UiUtils from "../../../utils/UiUtil";


@Builder
export function AudioBookShelfHomeBuilder(name: string, audioBookShelfLoginInfo: AudioBookShelfLoginInfo) {
  AbsHome({ param: audioBookShelfLoginInfo })
}

@Component
export struct AbsHome {

  @Builder
  LibraryItemView(library: LibraryModel) {
    Text(library.name)
      .margin({ bottom: "5vp" })
      .fontSize("16fp")
      .fontWeight(800)
      .fontColor($r('app.color.text_main'))
  }

  build() {
    NavDestination() {
      RelativeContainer() {
        Refresh({ refreshing: $$this.refreshing }) {
          Scroll() {
            Column() {
              ForEach(this.mLibraries, (library: LibraryModel, index) => {
                Column() {
                  this.LibraryItemView(library)
                }
                .width("100%")
                .alignItems(HorizontalAlign.Start)
                .margin({ bottom: "10vp" })
              })
            }
            .width("100%")
            .padding({
              top: 10,
              bottom: 10,
              left: 10,
              right: 10
            })
          }.width("100%")
        }
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
      })
      .height('100%')
      .width('100%')
    }
    .title(
      { main: this.title, sub: "Audio Book Shelf" })
    .menus(this.menuItems)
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
  absRequest: AbsRequest = new AbsRequest()
  param?: AudioBookShelfLoginInfo
  @State title: string = 'Audio Book Shelf';
  @State refreshing: boolean = false
  @State mLibraries: LibraryModel[] = []
  @State mLibraryItems: LibraryModel[] = []

  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })

  @State menuItems: Array<NavigationMenuItem> = [
    {
      value: 'search',
      symbolIcon: new SymbolGlyphModifier($r('sys.symbol.AI_search')),
      action: () => {
      }
    },
  ]

  onWillAppear() {
    this.title = this.param?.remark || '未命名'
    this.init()
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

  async init() {
    AbsCommon.absToken = this.param?.token as string
    this.loadingController.open()
    const response: ResponseResult = await this.absRequest.getAllLibraries()
    this.loadingController.close()
    if (response.errorCode === 0) {
      const data = response.data as LibrariesListResp
      this.mLibraries = data.libraries as LibraryModel[]
      // 根据libraryId获取items
      if (this.mLibraries.length > 0) {
        // 遍历获取所有library的items
        this.mLibraries.forEach((library, index) => {
          this.getLibraryItems(library.id || '', index)
        })
      }
    } else {
      UiUtils.toast("获取数据失败")
    }
  }

  // 根据libraryId获取items
  async getLibraryItems(libraryId: string, index: number) {
    const response: ResponseResult = await this.absRequest.getLibraryItems(libraryId)
    if (response.errorCode === 0) {
      const data = response.data as LibraryItemsResp
      this.mLibraryItems[index].items = data.results
      Logger.info("========== getLibraryItems success")
    } else {
      Logger.info("========== getLibraryItems fail")
    }
  }
}