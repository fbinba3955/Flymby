
//计算播放器大小参数
class CalculatePlayerSizeParam {

  windowWidth: number = 0
  windowHeight: number = 0
  videoWidth: number = 0
  videoHeight: number = 0

  constructor(
    windowWidth: number,
    windowHeight: number,
    videoWidth: number,
    videoHeight: number
  ) {
    this.windowWidth = windowWidth
    this.windowHeight = windowHeight
    this.videoWidth = videoWidth
    this.videoHeight = videoHeight
  }
}

// 计算播放器大小结果
class CalculatePlayerSizeResult {

  playerWidth: number = 0
  playerHeight: number = 0

  constructor(
    playerWidth: number,
    playerHeight: number
  ) {
    this.playerWidth = playerWidth
    this.playerHeight = playerHeight
  }
}

export { CalculatePlayerSizeParam, CalculatePlayerSizeResult }