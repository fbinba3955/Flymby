export interface ReportProgressRequest {
  CanSeek?:                boolean;
  Item?:                   Item;
  NowPlayingQueue?:        NowPlayingQueue[];
  PlaylistItemId?:         string;
  ItemId?:                 string;
  SessionId?:              string;
  MediaSourceId?:          string;
  AudioStreamIndex?:       number;
  SubtitleStreamIndex?:    number;
  IsPaused?:               boolean;
  IsMuted?:                boolean;
  PositionTicks?:          number;
  RunTimeTicks?:           number;
  PlaybackStartTimeTicks?: number;
  VolumeLevel?:            number;
  Brightness?:             number;
  AspectRatio?:            string;
  PlayMethod?:             string;
  LiveStreamId?:           string;
  PlaySessionId?:          string;
  RepeatMode?:             string;
}

export interface Item {
  Name?:                         string;
  OriginalTitle?:                string;
  ServerId?:                     string;
  Id?:                           string;
  Etag?:                         string;
  PlaylistItemId?:               string;
  DateCreated?:                  Date;
  ExtraType?:                    string;
  AirsBeforeSeasonNumber?:       number;
  AirsAfterSeasonNumber?:        number;
  AirsBeforeEpisodeNumber?:      number;
  DisplaySpecialsWithSeasons?:   boolean;
  CanDelete?:                    boolean;
  CanDownload?:                  boolean;
  HasSubtitles?:                 boolean;
  SupportsResume?:               boolean;
  PreferredMetadataLanguage?:    string;
  PreferredMetadataCountryCode?: string;
  SupportsSync?:                 boolean;
  Container?:                    string;
  SortName?:                     string;
  ForcedSortName?:               string;
  Video3DFormat?:                string;
  PremiereDate?:                 Date;
  ExternalUrls?:                 ExternalURL[];
  MediaSources?:                 MediaSource[];
  CriticRating?:                 number;
  GameSystemId?:                 number;
  GameSystem?:                   string;
  ProductionLocations?:          string[];
  Path?:                         string;
  OfficialRating?:               string;
  CustomRating?:                 string;
  ChannelId?:                    string;
  ChannelName?:                  string;
  Overview?:                     string;
  Taglines?:                     string[];
  Genres?:                       string[];
  CommunityRating?:              number;
  RunTimeTicks?:                 number;
  PlayAccess?:                   string;
  AspectRatio?:                  string;
  ProductionYear?:               number;
  Number?:                       string;
  ChannelNumber?:                string;
  IndexNumber?:                  number;
  IndexNumberEnd?:               number;
  ParentIndexNumber?:            number;
  RemoteTrailers?:               ExternalURL[];
  ProviderIds?:                  ImageTags;
  IsFolder?:                     boolean;
  ParentId?:                     string;
  Type?:                         string;
  People?:                       Person[];
  Studios?:                      GenreItem[];
  GenreItems?:                   GenreItem[];
  ParentLogoItemId?:             string;
  ParentBackdropItemId?:         string;
  ParentBackdropImageTags?:      string[];
  LocalTrailerCount?:            number;
  UserData?:                     UserData;
  RecursiveItemCount?:           number;
  ChildCount?:                   number;
  SeriesName?:                   string;
  SeriesId?:                     string;
  SeasonId?:                     string;
  SpecialFeatureCount?:          number;
  DisplayPreferencesId?:         string;
  Status?:                       string;
  AirTime?:                      string;
  AirDays?:                      string[];
  Tags?:                         string[];
  PrimaryImageAspectRatio?:      number;
  Artists?:                      string[];
  ArtistItems?:                  AlbumArtist[];
  Album?:                        string;
  CollectionType?:               string;
  DisplayOrder?:                 string;
  AlbumId?:                      string;
  AlbumPrimaryImageTag?:         string;
  SeriesPrimaryImageTag?:        string;
  AlbumArtist?:                  string;
  AlbumArtists?:                 AlbumArtist[];
  SeasonName?:                   string;
  MediaStreams?:                 MediaStream[];
  PartCount?:                    number;
  ImageTags?:                    ImageTags;
  BackdropImageTags?:            string[];
  ParentLogoImageTag?:           string;
  ParentArtItemId?:              string;
  ParentArtImageTag?:            string;
  SeriesThumbImageTag?:          string;
  SeriesStudio?:                 string;
  ParentThumbItemId?:            string;
  ParentThumbImageTag?:          string;
  ParentPrimaryImageItemId?:     string;
  ParentPrimaryImageTag?:        string;
  Chapters?:                     Chapter[];
  LocationType?:                 string;
  MediaType?:                    string;
  EndDate?:                      Date;
  LockedFields?:                 string[];
  LockData?:                     boolean;
  Width?:                        number;
  Height?:                       number;
  CameraMake?:                   string;
  CameraModel?:                  string;
  Software?:                     string;
  ExposureTime?:                 number;
  FocalLength?:                  number;
  ImageOrientation?:             string;
  Aperture?:                     number;
  ShutterSpeed?:                 number;
  Latitude?:                     number;
  Longitude?:                    number;
  Altitude?:                     number;
  IsoSpeedRating?:               number;
  SeriesTimerId?:                string;
  ChannelPrimaryImageTag?:       string;
  StartDate?:                    Date;
  CompletionPercentage?:         number;
  IsRepeat?:                     boolean;
  IsNew?:                        boolean;
  EpisodeTitle?:                 string;
  IsMovie?:                      boolean;
  IsSports?:                     boolean;
  IsSeries?:                     boolean;
  IsLive?:                       boolean;
  IsNews?:                       boolean;
  IsKids?:                       boolean;
  IsPremiere?:                   boolean;
  TimerId?:                      string;
  CurrentProgram?:               CurrentProgram;
  MovieCount?:                   number;
  SeriesCount?:                  number;
  AlbumCount?:                   number;
  SongCount?:                    number;
  MusicVideoCount?:              number;
}

export interface AlbumArtist {
  Name?: string;
  Id?:   string;
}

export interface Chapter {
  StartPositionTicks?: number;
  Name?:               string;
  ImageTag?:           string;
}

export interface CurrentProgram {
}

export interface ExternalURL {
  Name?: string;
  Url?:  string;
}

export interface GenreItem {
  Name?: string;
  Id?:   number;
}

export interface ImageTags {
  property1?: string;
  property2?: string;
}

export interface MediaSource {
  Protocol?:                   string;
  Id?:                         string;
  Path?:                       string;
  EncoderPath?:                string;
  EncoderProtocol?:            string;
  Type?:                       string;
  Container?:                  string;
  Size?:                       number;
  Name?:                       string;
  IsRemote?:                   boolean;
  RunTimeTicks?:               number;
  SupportsTranscoding?:        boolean;
  SupportsDirectStream?:       boolean;
  SupportsDirectPlay?:         boolean;
  IsInfiniteStream?:           boolean;
  RequiresOpening?:            boolean;
  OpenToken?:                  string;
  RequiresClosing?:            boolean;
  LiveStreamId?:               string;
  BufferMs?:                   number;
  RequiresLooping?:            boolean;
  SupportsProbing?:            boolean;
  Video3DFormat?:              string;
  MediaStreams?:               MediaStream[];
  Formats?:                    string[];
  Bitrate?:                    number;
  Timestamp?:                  string;
  RequiredHttpHeaders?:        ImageTags;
  TranscodingUrl?:             string;
  TranscodingSubProtocol?:     string;
  TranscodingContainer?:       string;
  AnalyzeDurationMs?:          number;
  ReadAtNativeFramerate?:      boolean;
  DefaultAudioStreamIndex?:    number;
  DefaultSubtitleStreamIndex?: number;
}

export interface MediaStream {
  Codec?:                  string;
  CodecTag?:               string;
  Language?:               string;
  ColorTransfer?:          string;
  ColorPrimaries?:         string;
  ColorSpace?:             string;
  Comment?:                string;
  TimeBase?:               string;
  CodecTimeBase?:          string;
  Title?:                  string;
  Extradata?:              string;
  VideoRange?:             string;
  DisplayTitle?:           string;
  DisplayLanguage?:        string;
  NalLengthSize?:          string;
  IsInterlaced?:           boolean;
  IsAVC?:                  boolean;
  ChannelLayout?:          string;
  BitRate?:                number;
  BitDepth?:               number;
  RefFrames?:              number;
  PacketLength?:           number;
  Channels?:               number;
  SampleRate?:             number;
  IsDefault?:              boolean;
  IsForced?:               boolean;
  Height?:                 number;
  Width?:                  number;
  AverageFrameRate?:       number;
  RealFrameRate?:          number;
  Profile?:                string;
  Type?:                   string;
  AspectRatio?:            string;
  Index?:                  number;
  Score?:                  number;
  IsExternal?:             boolean;
  DeliveryMethod?:         string;
  DeliveryUrl?:            string;
  IsExternalUrl?:          boolean;
  IsTextSubtitleStream?:   boolean;
  SupportsExternalStream?: boolean;
  Path?:                   string;
  PixelFormat?:            string;
  Level?:                  number;
  IsAnamorphic?:           boolean;
}

export interface Person {
  Name?:            string;
  Id?:              string;
  Role?:            string;
  Type?:            string;
  PrimaryImageTag?: string;
}

export interface UserData {
  Rating?:                number;
  PlayedPercentage?:      number;
  UnplayedItemCount?:     number;
  PlaybackPositionTicks?: number;
  PlayCount?:             number;
  IsFavorite?:            boolean;
  Likes?:                 boolean;
  LastPlayedDate?:        Date;
  Played?:                boolean;
  Key?:                   string;
  ItemId?:                string;
}

export interface NowPlayingQueue {
  Id?:             number;
  PlaylistItemId?: string;
}
