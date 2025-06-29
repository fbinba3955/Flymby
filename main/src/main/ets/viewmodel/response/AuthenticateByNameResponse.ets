export interface AuthenticateByNameResponse {
  User:        User;
  SessionInfo: SessionInfo;
  AccessToken: string;
  ServerId:    string;
}

export interface SessionInfo {
  PlayState:             PlayState;
  AdditionalUsers:       Object[];
  RemoteEndPoint:        string;
  Protocol:              string;
  PlayableMediaTypes:    Object[];
  PlaylistIndex:         number;
  PlaylistLength:        number;
  Id:                    string;
  ServerId:              string;
  UserId:                string;
  UserName:              string;
  UserPrimaryImageTag:   string;
  Client:                string;
  LastActivityDate:      Date;
  DeviceName:            string;
  InternalDeviceId:      number;
  DeviceId:              string;
  ApplicationVersion:    string;
  SupportedCommands:     Object[];
  SupportsRemoteControl: boolean;
}

export interface PlayState {
  CanSeek:        boolean;
  IsPaused:       boolean;
  IsMuted:        boolean;
  RepeatMode:     string;
  SubtitleOffset: number;
  Shuffle:        boolean;
  PlaybackRate:   number;
}

export interface User {
  Name:                      string;
  ServerId:                  string;
  Prefix:                    string;
  DateCreated:               Date;
  Id:                        string;
  PrimaryImageTag:           string;
  HasPassword:               boolean;
  HasConfiguredPassword:     boolean;
  LastLoginDate:             Date;
  LastActivityDate:          Date;
  Configuration:             Configuration;
  Policy:                    Policy;
  PrimaryImageAspectRatio:   number;
  HasConfiguredEasyPassword: boolean;
}

export interface Configuration {
  PlayDefaultAudioTrack:      boolean;
  DisplayMissingEpisodes:     boolean;
  SubtitleMode:               string;
  OrderedViews:               string[];
  LatestItemsExcludes:        Object[];
  MyMediaExcludes:            Object[];
  HidePlayedInLatest:         boolean;
  HidePlayedInMoreLikeThis:   boolean;
  HidePlayedInSuggestions:    boolean;
  RememberAudioSelections:    boolean;
  RememberSubtitleSelections: boolean;
  EnableNextEpisodeAutoPlay:  boolean;
  ResumeRewindSeconds:        number;
  IntroSkipMode:              string;
  EnableLocalPassword:        boolean;
}

export interface Policy {
  IsAdministrator:                  boolean;
  IsHidden:                         boolean;
  IsHiddenRemotely:                 boolean;
  IsHiddenFromUnusedDevices:        boolean;
  IsDisabled:                       boolean;
  LockedOutDate:                    number;
  AllowTagOrRating:                 boolean;
  BlockedTags:                      Object[];
  IsTagBlockingModeInclusive:       boolean;
  IncludeTags:                      Object[];
  EnableUserPreferenceAccess:       boolean;
  AccessSchedules:                  Object[];
  BlockUnratedItems:                Object[];
  EnableRemoteControlOfOtherUsers:  boolean;
  EnableSharedDeviceControl:        boolean;
  EnableRemoteAccess:               boolean;
  EnableLiveTvManagement:           boolean;
  EnableLiveTvAccess:               boolean;
  EnableMediaPlayback:              boolean;
  EnableAudioPlaybackTranscoding:   boolean;
  EnableVideoPlaybackTranscoding:   boolean;
  EnablePlaybackRemuxing:           boolean;
  EnableContentDeletion:            boolean;
  RestrictedFeatures:               Object[];
  EnableContentDeletionFromFolders: Object[];
  EnableContentDownloading:         boolean;
  EnableSubtitleDownloading:        boolean;
  EnableSubtitleManagement:         boolean;
  EnableSyncTranscoding:            boolean;
  EnableMediaConversion:            boolean;
  EnabledChannels:                  Object[];
  EnableAllChannels:                boolean;
  EnabledFolders:                   Object[];
  EnableAllFolders:                 boolean;
  InvalidLoginAttemptCount:         number;
  EnablePublicSharing:              boolean;
  RemoteClientBitrateLimit:         number;
  AuthenticationProviderId:         string;
  ExcludedSubFolders:               Object[];
  SimultaneousStreamLimit:          number;
  EnabledDevices:                   Object[];
  EnableAllDevices:                 boolean;
  AllowCameraUpload:                boolean;
  AllowSharingPersonalItems:        boolean;
}
