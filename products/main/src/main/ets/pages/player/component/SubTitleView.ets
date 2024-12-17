/**
 * 字幕组件
 * @description:
 * @author shijianting
 * @date 2024/12/17 13:02
 */
import { Logger } from "@ohos/common";
import StringUtil from "../../../utils/StringUtil";
import { SubTitleData } from "../../../viewmodel/media/SubTitleData"

@Component
export struct SubTitleView {
  @Builder
  customBuilder() {
  };

  // 使用父组件@Builder装饰的方法初始化子组件@BuilderParam
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  controller: SubTitleViewController = new SubTitleViewController();
  // 局域变量
  watchSubTitleTimer: number = 0
  @State currentOneSubTitle: SubTitleData | null = null
  // 外部设置变量
  @Prop subTitleContentList: SubTitleData[] = []
  @Prop currentTime: number = 0
  @Prop speed: string = '1f'

  aboutToAppear(): void {
    this.controller.startWatch = () => {
      this.startWatchSubTitle()
    }
    this.controller.stopWatch = () => {
      this.stopWatchSubTitle()
    }
  }

  // 开始监听字幕变化
  startWatchSubTitle() {
    // 创建一个10ms计时器，用来监控字幕变化
    this.watchSubTitleTimer = setInterval(() => {
      if (this.subTitleContentList && this.subTitleContentList?.length > 0) {
        const _item = this.subTitleContentList.find((ele, i) => {
          return (ele?.startTime || 9999999999) <= this.currentTime && (ele.endTime || -1) >= this.currentTime
        })
        if (!_item || (this.currentOneSubTitle as SubTitleData)?.id === _item?.id) {
          return
        }
        this.currentOneSubTitle = _item
        Logger.info("mCurrentOneSubTitle 展示字幕 id:", this.currentOneSubTitle?.id + "")
        if (this.currentOneSubTitle && this.currentOneSubTitle.startTime && this.currentOneSubTitle.endTime) {
          const duration = this.currentOneSubTitle?.endTime - this.currentOneSubTitle?.startTime
          const _speed = this.speed.replace('f', '')
          setTimeout(() => {
            Logger.info("mCurrentOneSubTitle 隐藏字幕 id:", this.currentOneSubTitle?.id + "")
            this.currentOneSubTitle = null
          }, duration / Number(_speed))
        }
      }
    }, 10)
  }

  stopWatchSubTitle() {
    clearInterval(this.watchSubTitleTimer)
  }

  build() {
    if (this.currentOneSubTitle?.text) {
      Column() {
        Text(StringUtil.removeHtmlTags(this.currentOneSubTitle?.text || ''))
          .fontSize(20)
          .fontColor($r('app.color.text_light'))
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor($r('app.color.background_dark'))
      .opacity(0.6)
      .padding({
        left: 10,
        right: 10,
        top: 5,
        bottom: 5
      })
    }
  }
}

// 定义controller对象
export class SubTitleViewController {
  startWatch = () => {
  }
  stopWatch = () => {
  }
}