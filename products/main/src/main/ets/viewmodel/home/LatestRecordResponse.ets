export interface LatestRecordsResponse {
  Name:              string;
  ServerId:          ServerID;
  Id:                string;
  RunTimeTicks?:     number;
  IsFolder:          boolean;
  Type:              Type;
  UserData:          UserData;
  Status?:           Status;
  AirDays?:          Object[];
  ImageTags:         ImageTags;
  BackdropImageTags: string[];
  EndDate?:          Date;
  MediaType?:        string;
}

export interface ImageTags {
  Primary?: string;
  Logo?:    string;
  Thumb?:   string;
}

export enum ServerID {
  D67Bf4F9Fc064F37Afcf353F61Ba8De0 = "d67bf4f9fc064f37afcf353f61ba8de0",
}

export enum Status {
  Continuing = "Continuing",
  Ended = "Ended",
}

export enum Type {
  Movie = "Movie",
  Series = "Series",
}

export interface UserData {
  UnplayedItemCount?:    number;
  PlaybackPositionTicks: number;
  PlayCount:             number;
  IsFavorite:            boolean;
  Played:                boolean;
}
