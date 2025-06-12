export interface ItemResp {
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
  lastScan?:         number;
  scanVersion?:      string;
  isMissing?:        boolean;
  isInvalid?:        boolean;
  mediaType?:        string;
  media?:            Media;
  libraryFiles?:     LibraryFile[];
  size?:             number;
  rssFeed?:          null;
}

export interface LibraryFile {
  ino?:             string;
  metadata?:        LibraryFileMetadata;
  isSupplementary?: null;
  addedAt?:         number;
  updatedAt?:       number;
  fileType?:        string;
}

export interface LibraryFileMetadata {
  filename?:    string;
  ext?:         string;
  path?:        string;
  relPath?:     string;
  size?:        number;
  mtimeMs?:     number;
  ctimeMs?:     number;
  birthtimeMs?: number;
}

export interface Media {
  id?:            string;
  libraryItemId?: string;
  metadata?:      MediaMetadata;
  coverPath?:     null;
  tags?:          object[];
  audioFiles?:    AudioFile[];
  chapters?:      Chapter[];
  duration?:      number;
  size?:          number;
  tracks?:        Track[];
  ebookFile?:     null;
}

export interface AudioFile {
  index?:                number;
  ino?:                  string;
  metadata?:             LibraryFileMetadata;
  addedAt?:              number;
  updatedAt?:            number;
  trackNumFromMeta?:     null;
  discNumFromMeta?:      null;
  trackNumFromFilename?: number;
  discNumFromFilename?:  null;
  manuallyVerified?:     boolean;
  exclude?:              boolean;
  error?:                null;
  format?:               string;
  duration?:             number;
  bitRate?:              number;
  language?:             null;
  codec?:                string;
  timeBase?:             string;
  channels?:             number;
  channelLayout?:        string;
  chapters?:             object[];
  embeddedCoverArt?:     null;
  metaTags?:             MetaTags;
  mimeType?:             string;
  chapter?:              Chapter; // 手动加的
}

export interface MetaTags {
  tagAlbum?:       string;
  tagArtist?:      string;
  tagGenre?:       string;
  tagTitle?:       string;
  tagTrack?:       string;
  tagAlbumArtist?: string;
  tagComposer?:    string;
}

export interface Chapter {
  id?:    number;
  start?: number;
  end?:   number;
  title?: string;
}

export interface MediaMetadata {
  title?:             string;
  titleIgnorePrefix?: string;
  subtitle?:          null;
  authors?:           Author[];
  narrators?:         string[];
  series?:            Series[];
  genres?:            string[];
  publishedYear?:     null;
  publishedDate?:     null;
  publisher?:         null;
  description?:       null;
  isbn?:              null;
  asin?:              null;
  language?:          null;
  explicit?:          boolean;
  authorName?:        string;
  authorNameLF?:      string;
  narratorName?:      string;
  seriesName?:        string;
  abridged?:          boolean;
}

export interface Author {
  id?:   string;
  name?: string;
}

export interface Series {
  id?:   string;
  name?: string;
}

export interface Track {
  index?:       number;
  startOffset?: number;
  duration?:    number;
  title?:       string;
  contentUrl?:  string;
  mimeType?:    string;
  codec?:       string;
  metadata?:    LibraryFileMetadata;
}
