export interface EpisodeDetailResponse {
  Name:                    string;
  ServerId:                string;
  Id:                      string;
  Etag:                    string;
  DateCreated:             string;
  CanDelete:               boolean;
  CanDownload:             boolean;
  PresentationUniqueKey:   string;
  SupportsSync:            boolean;
  Container:               string;
  SortName:                string;
  ForcedSortName:          string;
  PremiereDate:            string;
  ExternalUrls:            ExternalURL[];
  MediaSources:            MediaSource[];
  Path:                    string;
  Overview:                string;
  Taglines:                Object[];
  Genres:                  string[];
  RunTimeTicks:            number;
  Size:                    number;
  FileName:                string;
  Bitrate:                 number;
  ProductionYear:          number;
  EndDate:                 string;
  IndexNumber:             number;
  ParentIndexNumber:       number;
  RemoteTrailers:          Object[];
  ProviderIds:             String;
  IsFolder:                boolean;
  ParentId:                string;
  Type:                    string;
  People:                  Person[];
  Studios:                 Studio[];
  GenreItems:              Object[];
  TagItems:                Object[];
  ParentLogoItemId:        string;
  ParentBackdropItemId:    string;
  ParentBackdropImageTags: string[];
  LocalTrailerCount:       number;
  UserData:                UserData;
  SeriesName:              string;
  SeriesId:                string;
  SeasonId:                string;
  DisplayPreferencesId:    string;
  PrimaryImageAspectRatio: number;
  SeriesPrimaryImageTag:   string;
  SeasonName:              string;
  MediaStreams:            MediaStream[];
  PartCount:               number;
  ImageTags:               ImageTags;
  BackdropImageTags:       Object[];
  ParentLogoImageTag:      string;
  Chapters:                Chapter[];
  MediaType:               string;
  LockedFields:            Object[];
  LockData:                boolean;
  Width:                   number;
  Height:                  number;
  CommunityRating:                  number;
}

export interface Chapter {
  StartPositionTicks: number;
  Name:               string;
  MarkerType:         string;
  ChapterIndex:       number;
}

export interface Studio {
  Name: string;
  Id:   string;
}

export interface ExternalURL {
  Name: string;
  Url:  string;
}

export interface ImageTags {
  Primary: string;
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
  AddApiKeyToDirectStreamUrl: boolean;
  ReadAtNativeFramerate:      boolean;
  DefaultAudioStreamIndex:    number;
  ItemId:                     string;
}

export interface MediaStream {
  Codec:                           string;
  Language?:                       string;
  ColorTransfer?:                  string;
  ColorPrimaries?:                 string;
  ColorSpace?:                     string;
  TimeBase:                        string;
  VideoRange?:                     string;
  Title:                           string;
  DisplayTitle:                    string;
  DisplayLanguage?:                string;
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

export interface Person {
  Name:            string;
  Id:              string;
  Role:            string;
  Type:            string;
  PrimaryImageTag: string;
}

export interface ProviderIDS {
  Tvdb: string;
}

export interface UserData {
  PlayedPercentage:      number;
  PlaybackPositionTicks: number;
  PlayCount:             number;
  IsFavorite:            boolean;
  LastPlayedDate:        string;
  Played:                boolean;
}
