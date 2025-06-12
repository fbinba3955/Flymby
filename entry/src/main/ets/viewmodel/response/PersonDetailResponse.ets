export interface PersonDetailResponse {
  Name?:                    string;
  ServerId?:                string;
  Id?:                      string;
  Etag?:                    string;
  DateCreated?:             Date;
  CanDelete?:               boolean;
  CanDownload?:             boolean;
  PresentationUniqueKey?:   string;
  SortName?:                string;
  ForcedSortName?:          string;
  PremiereDate?:            Date;
  ExternalUrls?:            ExternalURL[];
  ProductionLocations?:     string[];
  Overview?:                string;
  Taglines?:                Object[];
  ProductionYear?:          number;
  RemoteTrailers?:          Object[];
  ProviderIds?:             ProviderIDS;
  Type?:                    string;
  TagItems?:                Object[];
  UserData?:                UserData;
  DisplayPreferencesId?:    string;
  PrimaryImageAspectRatio?: number;
  ImageTags?:               ImageTags;
  BackdropImageTags?:       Object[];
  LockedFields?:            Object[];
  LockData?:                boolean;
}

export interface ExternalURL {
  Name?: string;
  Url?:  string;
}

export interface ImageTags {
  Primary?: string;
}

export interface ProviderIDS {
  Tmdb?: string;
  Imdb?: string;
}

export interface UserData {
  PlaybackPositionTicks?: number;
  PlayCount?:             number;
  IsFavorite?:            boolean;
  Played?:                boolean;
}
