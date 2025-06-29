/**
 * 个人媒体类别
 */
export interface MediaSortResponse {
  Items:            Item[];
  TotalRecordCount: number;
}

export interface Item {
  Name:                     string;
  ServerId:                 ServerID;
  Id:                       string;
  Guid:                     string;
  Etag:                     Etag;
  DateCreated:              Date;
  CanDelete:                boolean;
  CanDownload:              boolean;
  PresentationUniqueKey:    string;
  SortName:                 string;
  ForcedSortName:           string;
  ExternalUrls:             Object[];
  Taglines:                 Object[];
  RemoteTrailers:           Object[];
  ProviderIds:              ProviderIDS;
  IsFolder:                 boolean;
  ParentId:                 string;
  Type:                     Type;
  UserData:                 UserData;
  ChildCount:               number;
  DisplayPreferencesId:     string;
  PrimaryImageAspectRatio?: number;
  CollectionType?:          string;
  ImageTags:                ImageTags;
  BackdropImageTags:        Object[];
  LockedFields:             Object[];
  LockData:                 boolean;
  Path?:                    string;
  FileName?:                string;
}

export enum Etag {
  A63F4A114Efeba24680A7Ec71Cceba95 = "a63f4a114efeba24680a7ec71cceba95",
  The4E13Aadf5597Ace8365223B1691633F8 = "4e13aadf5597ace8365223b1691633f8",
  The713D1153C0C1F99239F9673F8A034191 = "713d1153c0c1f99239f9673f8a034191",
}

export interface ImageTags {
  Primary?: string;
}

export interface ProviderIDS {
}

export enum ServerID {
  D67Bf4F9Fc064F37Afcf353F61Ba8De0 = "d67bf4f9fc064f37afcf353f61ba8de0",
}

export enum Type {
  CollectionFolder = "CollectionFolder",
  UserView = "UserView",
}

export interface UserData {
  PlaybackPositionTicks: number;
  IsFavorite:            boolean;
  Played:                boolean;
}
