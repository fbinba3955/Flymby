import { SubTitleData } from "./SubTitleData"

/**
 * 播放器用来展示字幕的
 */
export class SubTitleInfo {
  title: string
  subTitle?: string
  subTitleContentList?: SubTitleData

  constructor() {
    this.title = ""
    this.subTitle = ""
  }
}
