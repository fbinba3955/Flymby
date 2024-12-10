import { EpisodesItem } from "../response/EpisodesResponse"

/**
 * @description: IjkPlayer播放页面参数
 * @author shijianting
 * @date 2024/12/10 08:13
 * @version 1.0
 */
export class IjkPlayerParam {
  videoType?: string = ""
  itemId?: string
  itemName?: string
  items?: EpisodesItem[]
  currentIndex?: number
  mediaUrl?: string
  source?: string

  constructor() {
  }
}