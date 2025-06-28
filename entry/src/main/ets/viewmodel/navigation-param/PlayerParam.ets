import { EpisodeDetailResponse, UserData } from "../response/EpisodeDetailResponse"
import { EpisodesItem } from "../response/EpisodesResponse"

/**
 * @description: IjkPlayer播放页面参数
 * @author shijianting
 * @date 2024/12/10 08:13
 * @version 1.0
 */
export class PlayerParam {
  // 播放类型
  // list:列表播放 items必要
  // single:单个播放 mediaUrl必要
  videoType?: string = ""
  playerType: string = 'default' // 默认播放器类型，default: 默认播放器，wl:万里播放器
  itemId?: string
  itemName?: string
  subName?: string
  items?: EpisodesItem[]
  item?: EpisodeDetailResponse
  currentIndex?: number
  mediaUrl?: string
  source?: string
  playPercent?: number
  coverUrl?: string
  videoStreamIndex: number = 0 // 视频流索引

  constructor() {
  }
}
