/**
 * PlaybackInfoPostParam
 * POST方式请求Body参数
 */

export class PlaybackInfoPostParam {
  DeviceProfile?: DeviceProfile;
}

export class DeviceProfile {
  SubtitleProfiles?:                 SubtitleProfile[];
  CodecProfiles?:                    CodecProfile[];
  MaxStreamingBitrate?:              number;
  TranscodingProfiles?:              TranscodingProfile[];
  DirectPlayProfiles?:               DirectPlayProfile[];
  ResponseProfiles?:                 ResponseProfile[];
  MusicStreamingTranscodingBitrate?: number;
  MaxStaticBitrate?:                 number;
}

export class CodecProfile {
  Codec?:           string;
  Type?:            string;
  ApplyConditions?: ApplyCondition[];
}

export class ApplyCondition {
  Property?:   string;
  Value?:      string;
  Condition?:  string;
  IsRequired?: boolean;
}

export class DirectPlayProfile {
  Container?:  string;
  Type?:       string;
  VideoCodec?: string;
  AudioCodec?: string;
}

export class ResponseProfile {
  MimeType?:  string;
  Type?:      string;
  Container?: string;
}

export class SubtitleProfile {
  Method?: string;
  Format?: string;
}

export class TranscodingProfile {
  Container?:           string;
  AudioCodec?:          string;
  VideoCodec?:          string;
  BreakOnNonKeyFrames?: boolean;
  Type?:                string;
  MaxAudioChannels?:    string;
  Protocol?:            string;
  Context?:             string;
  MinSegments?:         number;
}
