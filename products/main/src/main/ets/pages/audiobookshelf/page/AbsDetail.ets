/**
 * 媒体详情页
 * @description:
 * @author shijianting
 * @date 2025/1/22 18:57
 */

import ResponseResult from "../../../api/ResponseResult";
import UiUtils from "../../../utils/UiUtil";
import LoadingDialogView from "../../../view/Dialog/LoadingDialogView";
import { AbsRequest } from "../api/AbsRequest";
import { ItemResp } from "../model/resp/ItemResp";


@Builder
export function AudioBookShelfDetailBuilder(name: string, params: Record<string, string>) {
  AudioBookShelfDetail({ params: params })
}

@Component
export struct AudioBookShelfDetail {

  build() {
    NavDestination() {
      RelativeContainer() {

        Column() {

        }
        .padding({
          top: 10,
          bottom: 10,
          left: 10,
          right: 10
        })
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
        })
      }
      .height('100%')
      .width('100%')
    }
    .title(
      { main: this.title, sub: this.subTitle })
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
  @State subTitle: string = ''
  itemId: string = ''
  absRequest: AbsRequest = new AbsRequest()
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })

  onWillAppear() {
    this.itemId = (this.params && this.params['itemId']) || ''
    this.init()
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

  async init() {
    this.loadingController.open()
    // 获取item的详细信息
    const response: ResponseResult = await this.absRequest.getItem(this.itemId)
    this.loadingController.close()
    if (response.errorCode === 0) {
      const data: ItemResp = response.data as ItemResp
      let _title = data.media?.metadata?.title || ''
      // 截断_title,超过20个字符的部分用...代替
      if (_title.length > 20) {
        _title = _title.substring(0, 20) + '...'
      }
      this.title = _title
      this.subTitle = data.media?.metadata?.authors?.map(ele => ele.name).join() || '作者：未知'
      // 截断subTitle,超过20个字符的部分用...代替
      if (this.subTitle.length > 20) {
        this.subTitle = this.subTitle.substring(0, 20) + '...'
      }
    } else {
      UiUtils.toast('获取item信息失败:' + response.errorMsg)
    }
  }
}