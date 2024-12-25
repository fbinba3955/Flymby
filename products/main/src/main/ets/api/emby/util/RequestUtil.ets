import { PlaybackInfoPostParam } from "../../../viewmodel/request/PlaybackInfoPostParam";
import PlaybackInfoPostParamJson from "../json/PlaybackInfoPostParamJson.json";

/**
 * Create a common body param for playback requests
 */
export function createPlaybackCommonBodyParam(): PlaybackInfoPostParam {
  let playbackInfoPostParam: PlaybackInfoPostParam = new PlaybackInfoPostParam();
  playbackInfoPostParam = PlaybackInfoPostParamJson;
  console.log("playbackInfoPostParam: ", JSON.stringify(playbackInfoPostParam));
  return playbackInfoPostParam;
}