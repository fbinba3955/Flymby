export interface ResumesResponse {
  Items:            Item[];
  TotalRecordCount: number;
}

export interface Item {
  Name:                     string;
  ServerId:                 string;
  Id:                       string;
  RunTimeTicks:             number;
  IndexNumber:              number;
  ParentIndexNumber:        number;
  IsFolder:                 boolean;
  Type:                     string;
  ParentLogoItemId?:        string;
  ParentBackdropItemId?:    string;
  ParentBackdropImageTags?: string[];
  UserData:                 UserData;
  SeriesName:               string;
  SeriesId:                 string;
  SeasonId:                 string;
  SeriesPrimaryImageTag?:   string;
  SeasonName:               string;
  ImageTags:                ImageTags;
  BackdropImageTags:        Object[];
  ParentLogoImageTag?:      string;
  MediaType:                string;
  ParentThumbItemId?:       string;
  ParentThumbImageTag?:     string;
}

export interface ImageTags {
  Primary: string;
}

export enum Type {
  Episode = "Episode",
}

export interface UserData {
  PlayedPercentage?:     number;
  PlaybackPositionTicks: number;
  PlayCount:             number;
  IsFavorite:            boolean;
  Played:                boolean;
}
