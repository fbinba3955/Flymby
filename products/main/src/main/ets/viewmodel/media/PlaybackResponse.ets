export interface PlaybackResponse {
  MediaSources:  MediaSource[];
  PlaySessionId: string;
}

export interface MediaSource {
  Protocol:                   string;
  Id:                         string;
  Path:                       string;
  Type:                       string;
  Container:                  string;
  Size:                       number;
  Name:                       string;
  IsRemote:                   boolean;
  HasMixedProtocols:          boolean;
  RunTimeTicks:               number;
  SupportsTranscoding:        boolean;
  SupportsDirectStream:       boolean;
  SupportsDirectPlay:         boolean;
  IsInfiniteStream:           boolean;
  RequiresOpening:            boolean;
  RequiresClosing:            boolean;
  RequiresLooping:            boolean;
  SupportsProbing:            boolean;
  MediaStreams:               MediaStream[];
  Formats:                    Object[];
  Bitrate:                    number;
  RequiredHttpHeaders:        RequiredHTTPHeaders;
  DirectStreamUrl:            string;
  AddApiKeyToDirectStreamUrl: boolean;
  ReadAtNativeFramerate:      boolean;
  DefaultAudioStreamIndex:    number;
  ItemId:                     string;
}

export interface MediaStream {
  Codec:                           string;
  CodecTag:                        string;
  Language:                        string;
  Title:                           string;
  ColorTransfer?:                  string;
  DisplayLanguage?:                string;
  SubtitleLocationType?:           string;
  ColorPrimaries?:                 string;
  ColorSpace?:                     string;
  TimeBase:                        string;
  VideoRange?:                     string;
  DisplayTitle:                    string;
  NalLengthSize?:                  string;
  IsInterlaced:                    boolean;
  BitRate:                         number;
  BitDepth?:                       number;
  RefFrames?:                      number;
  IsDefault:                       boolean;
  IsForced:                        boolean;
  IsHearingImpaired:               boolean;
  Height?:                         number;
  Width?:                          number;
  AverageFrameRate?:               number;
  RealFrameRate?:                  number;
  Profile:                         string;
  Type:                            string;
  AspectRatio?:                    string;
  Index:                           number;
  IsExternal:                      boolean;
  IsTextSubtitleStream:            boolean;
  SupportsExternalStream:          boolean;
  Protocol:                        string;
  PixelFormat?:                    string;
  Level?:                          number;
  IsAnamorphic?:                   boolean;
  ExtendedVideoType:               string;
  ExtendedVideoSubType:            string;
  ExtendedVideoSubTypeDescription: string;
  AttachmentSize:                  number;
  ChannelLayout?:                  string;
  Channels?:                       number;
  SampleRate?:                     number;
}

export interface RequiredHTTPHeaders {
}
