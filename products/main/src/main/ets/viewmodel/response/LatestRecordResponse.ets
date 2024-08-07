export interface LatestRecordResponse {
  Name:                    string;
  ServerId:                string;
  Id:                      string;
  RunTimeTicks?:           number;
  IsFolder:                boolean;
  Type:                    string;
  UserData:                UserData;
  Status:                  string;
  AirDays:                 Object[];
  PrimaryImageAspectRatio: number;
  ImageTags:               ImageTags;
  EndDate?:                Date;
}

export interface ImageTags {
  Primary: string;
}

export interface UserData {
  UnplayedItemCount:     number;
  PlaybackPositionTicks: number;
  PlayCount:             number;
  IsFavorite:            boolean;
  Played:                boolean;
}
