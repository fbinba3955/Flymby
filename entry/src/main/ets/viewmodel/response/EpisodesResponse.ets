export interface EpisodesResponse {
  Items:            EpisodesItem[];
  TotalRecordCount: number;
}

export interface EpisodesItem {
  Name:                    string;
  ServerId:                string;
  Id:                      string;
  CanDelete:               boolean;
  CanDownload:             boolean;
  SupportsSync:            boolean;
  PremiereDate:            Date;
  RunTimeTicks:            number;
  ProductionYear:          number;
  IndexNumber:             number;
  ParentIndexNumber:       number;
  IsFolder:                boolean;
  Type:                    string;
  ParentLogoItemId:        string;
  ParentBackdropItemId:    string;
  ParentBackdropImageTags: string[];
  UserData:                UserData;
  SeriesName:              string;
  SeriesId:                string;
  SeasonId:                string;
  PrimaryImageAspectRatio: number;
  SeriesPrimaryImageTag:   string;
  SeasonName:              string;
  ImageTags:               ImageTags;
  BackdropImageTags:       Object[];
  ParentLogoImageTag:      string;
  MediaType:               string;
}

export interface ImageTags {
  Primary: string;
}

export interface UserData {
  PlaybackPositionTicks: number;
  PlayCount:             number;
  IsFavorite:            boolean;
  Played:                boolean;
  PlayedPercentage?:     number;
}
