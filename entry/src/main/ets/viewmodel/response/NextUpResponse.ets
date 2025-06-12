export interface NextUpResponse {
  Items:            Item[];
  TotalRecordCount: number;
}

export interface Item {
  Name:                    string;
  ServerId:                string;
  Id:                      string;
  CanDelete:               boolean;
  CanDownload:             boolean;
  SupportsSync:            boolean;
  Container:               string;
  PremiereDate:            Date;
  RunTimeTicks:            number;
  ProductionYear:          number;
  IndexNumber:             number;
  ParentIndexNumber:       number;
  IsFolder:                boolean;
  Type:                    string;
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
  MediaType:               string;
}

export interface ImageTags {
  Primary: string;
}

export interface UserData {
  PlaybackPositionTicks: number;
  PlayedPercentage:      number;
  PlayCount:             number;
  IsFavorite:            boolean;
  Played:                boolean;
}
