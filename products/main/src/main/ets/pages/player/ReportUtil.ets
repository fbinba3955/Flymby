import { Logger } from "@ohos/common";
import { MediaRequest } from "../../api/emby/MediaRequest";
import ResponseResult from "../../api/ResponseResult";
import StringUtil from "../../utils/StringUtil";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import { PlayerStatus } from "./model";

// 上报播放开始
async function doReportPlay(playbackInfo: PlaybackResponse, itemId: string, currentTime: number) {
  const firstMediaSource: MediaSource = playbackInfo?.MediaSources[0]
  const response: ResponseResult = await MediaRequest.reportPlaybackStart({
    ItemId: itemId,
    PlaySessionId: playbackInfo?.PlaySessionId,
    MediaSourceId: firstMediaSource.Id,
    PositionTicks: StringUtil.ms2Ticks(currentTime),
  })
  if (response.errorCode !== 0) {
    Logger.warn("报告播放失败")
  }
}

// 上报播放中进度
async function doReportProgress(playbackInfo: PlaybackResponse, itemId: string, currentTime: number,
  playerStatus: PlayerStatus) {
  const firstMediaSource: MediaSource = playbackInfo?.MediaSources[0]
  const response: ResponseResult = await MediaRequest.reportProgress({
    ItemId: itemId,
    PlaySessionId: playbackInfo?.PlaySessionId,
    MediaSourceId: firstMediaSource.Id,
    PositionTicks: StringUtil.ms2Ticks(currentTime),
    IsPaused: playerStatus === PlayerStatus.PAUSED,
    VolumeLevel: 100,
    CanSeek: true
  })
  if (response.errorCode !== 0) {
    Logger.warn("报告播放进度失败")
  }
}

// 报告播放结束
async function doReportStop(playbackInfo: PlaybackResponse, itemId: string, currentTime: number) {
  const firstMediaSource: MediaSource = playbackInfo?.MediaSources[0]
  const response: ResponseResult = await MediaRequest.reportPlaybackStopped({
    ItemId: itemId,
    PlaySessionId: playbackInfo?.PlaySessionId,
    MediaSourceId: firstMediaSource.Id,
    PositionTicks: StringUtil.ms2Ticks(currentTime),
  })
  if (response.errorCode !== 0) {
    Logger.warn("报告播放结束失败")
  }
}

export {
  doReportPlay, doReportProgress, doReportStop
};