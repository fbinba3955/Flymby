export interface GenresResponse {
  Items?:            Item[];
  TotalRecordCount?: number;
}

export interface Item {
  Name?:                    string;
  ServerId?:                string;
  Id?:                      string;
  Prefix?:                  string;
  CanDelete?:               boolean;
  SupportsSync?:            boolean;
  Type?:                    string;
  UserData?:                UserData;
  PrimaryImageAspectRatio?: number;
  ImageTags?:               ImageTags;
  BackdropImageTags?:       Object[];
}

export interface ImageTags {
  Primary?: string;
}

export interface UserData {
  PlaybackPositionTicks?: number;
  PlayCount?:             number;
  IsFavorite?:            boolean;
  Played?:                boolean;
}
