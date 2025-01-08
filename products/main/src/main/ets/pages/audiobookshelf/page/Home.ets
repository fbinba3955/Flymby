/**
 * AudioBookShelf首页
 * @description:
 * @author shijianting
 * @date 2025/1/8 17:13
 */

import { httpRequestPostWithHeaders } from "../../../api/HttpService";
import to from "../../../utils/to";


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

  onWillAppear() {
    this.init()
  }

  async init() {
    const param: Record<string, Object> = {
      "username": "admin",
      "password": "Sjt3953395",
    }
    const header: Record<string, string> = {
      "Content-Type": "application/json",
    }
    const result = await to(httpRequestPostWithHeaders("http://home.881023.top:13378/login", param, header))
  }

  onWillDisappear() {

  }

  onShown() {

  }

  onHidden() {

  }

}