/**
 * AudioBookShelf首页
 * @description:
 * @author shijianting
 * @date 2025/1/8 17:13
 */

import { Logger } from "@ohos/common";
import { httpRequestPostWithHeaders } from "../../../api/HttpService";
import ResponseResult from "../../../api/ResponseResult";
import to from "../../../utils/to";
import { Request } from "../api/Request";


@Builder
export function AudioBookShelfHomeBuilder() {
  Home()
}

@Component
export struct Home {
  @State title: string = 'title';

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
    .title(this.title)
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
  request: Request = new Request()

  onWillAppear() {
    this.init()
  }

  async init() {
    const response: ResponseResult = await this.request.login('admin', 'Sjt3953395')
    if (response.errorCode !== 0) {
      Logger.warn("失败了")
    }
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

}