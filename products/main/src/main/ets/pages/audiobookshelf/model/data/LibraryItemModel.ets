export interface LibraryItemModel {
  id?:               string;
  ino?:              string;
  oldLibraryItemId?: null;
  libraryId?:        string;
  folderId?:         string;
  path?:             string;
  relPath?:          string;
  isFile?:           boolean;
  mtimeMs?:          number;
  ctimeMs?:          number;
  birthtimeMs?:      number;
  addedAt?:          number;
  updatedAt?:        number;
  isMissing?:        boolean;
  isInvalid?:        boolean;
  mediaType?:        string;
  media?:            Media;
  numFiles?:         number;
  size?:             number;
}

export interface Media {
  id?:            string;
  metadata?:      Metadata;
  coverPath?:     null | string;
  tags?:          Object[];
  numTracks?:     number;
  numAudioFiles?: number;
  numChapters?:   number;
  duration?:      number;
  size?:          number;
}

export interface Metadata {
  title?:             string;
  titleIgnorePrefix?: string;
  subtitle?:          null;
  authorName?:        string;
  authorNameLF?:      string;
  narratorName?:      string;
  seriesName?:        string;
  genres?:            string[];
  publishedYear?:     null | string;
  publishedDate?:     null;
  publisher?:         null;
  description?:       null | string;
  isbn?:              null;
  asin?:              null;
  language?:          null;
  explicit?:          boolean;
  abridged?:          boolean;
}