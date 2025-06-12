/**
 * PlaybackInfoUrlParam
 * POST方式请求url拼接参数
 */

export class PlaybackInfoUrlParam {
  UserId: string = '';
  IsPlayback: boolean = false;
  AutoOpenLiveStream: boolean = false;
  StartTimeTicks: number = 0;
  MaxStreamingBitrate: number = 2147483647;
}
