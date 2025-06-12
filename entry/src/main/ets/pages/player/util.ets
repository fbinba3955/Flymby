import { Logger } from '@ohos/common';
import { CalculatePlayerSizeParam, CalculatePlayerSizeResult } from './model/CalculatePlayerSizeData';


// 计算播放器宽高
function calculatePlayerSize(param: CalculatePlayerSizeParam): CalculatePlayerSizeResult  {
  let result = new CalculatePlayerSizeResult(0, 0);
  // 如果param中有一个参数为0，则返回null
  if (param.windowWidth === 0 || param.windowHeight === 0 || param.videoWidth === 0 || param.videoHeight === 0) {
    result.playerWidth = 0;
    result.playerHeight = 0;
    return result;
  }
  // 计算视频展示区域
  const screenWidth = param.windowWidth
  const screenHeight = param.windowHeight
  const videoWidth = param.videoWidth
  const videoHeight = param.videoHeight
  // 计算视频的宽高比
  const videoAspectRatio = videoWidth / videoHeight;
  // 根据屏幕宽高比和视频宽高比，确定展示组件的宽高
  let displayWidth: number, displayHeight: number;
  // 屏幕宽高比大于视频宽高比时，以屏幕高度为基准计算宽度
  if (screenWidth / screenHeight > videoAspectRatio) {
    displayHeight = screenHeight;
    displayWidth = screenHeight * videoAspectRatio;
  } else {
    // 屏幕宽高比小于视频宽高比时，以屏幕宽度为基准计算高度
    displayWidth = screenWidth;
    displayHeight = screenWidth / videoAspectRatio;
  }
  result.playerWidth = displayWidth;
  result.playerHeight = displayHeight;
  Logger.info("=========== calculatePlayerSize",
    screenWidth + ' ' + screenHeight + ' ' + videoWidth + ' ' + videoHeight + ' ' + displayWidth + " " +
      displayHeight)
  return result;
}

export { calculatePlayerSize };