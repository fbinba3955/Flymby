import { Logger } from "@ohos/common";
import { LogUtil } from "@pura/harmony-utils";
import { MediaRequest } from "../../api/emby/MediaRequest";
import ResponseResult from "../../api/ResponseResult";
import StringUtil from "../../utils/StringUtil";
import { MediaSource, PlaybackResponse } from "../../viewmodel/media/PlaybackResponse";
import { PlayerStatus } from "./model";

// 上报播放开始
async function doReportPlay(playbackInfo: PlaybackResponse, itemId: string, currentTime: number) {
  const firstMediaSource: MediaSource = playbackInfo?.MediaSources[0]
  LogUtil.info("报告播放开始执行 - itemId:", itemId, "playSessionId:", playbackInfo?.PlaySessionId,
    "mediaSourceId:", firstMediaSource.Id)
  const response: ResponseResult = await MediaRequest.reportPlaybackStart({
    ItemId: itemId,
    PlaySessionId: playbackInfo?.PlaySessionId,
    MediaSourceId: firstMediaSource.Id,
    PositionTicks: StringUtil.ms2Ticks(currentTime),
  })
  if (response.errorCode !== 0) {
    Logger.warn("报告播放开始失败")
  }
}

// 上报播放中进度
async function doReportProgress(playbackInfo: PlaybackResponse, itemId: string, currentTime: number,
  playerStatus: PlayerStatus) {
  const firstMediaSource: MediaSource = playbackInfo?.MediaSources[0]
  Logger.debug("报告播放进度成功 - itemId:", itemId, "playSessionId:", playbackInfo?.PlaySessionId,
    "mediaSourceId:", firstMediaSource.Id, "currentTime:", currentTime + "")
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
  LogUtil.info("报告播放结束成功 - itemId:", itemId, "playSessionId:", playbackInfo?.PlaySessionId,
    "mediaSourceId:", firstMediaSource.Id, "currentTime:", currentTime + "")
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
