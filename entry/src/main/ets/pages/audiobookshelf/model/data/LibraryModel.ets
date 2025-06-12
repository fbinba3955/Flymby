import { LibraryItemModel } from "./LibraryItemModel";

export interface LibraryModel {
  id?:              string;
  name?:            string;
  folders?:         Folder[];
  displayOrder?:    number;
  icon?:            string;
  mediaType?:       string;
  provider?:        string;
  settings?:        Settings;
  lastScan?:        number | null;
  lastScanVersion?: null | string;
  createdAt?:       number;
  lastUpdate?:      number;
  items?:           LibraryItemModel[];
}

export interface Folder {
  id?:        string;
  fullPath?:  string;
  libraryId?: string;
  addedAt?:   number;
}

export interface Settings {
  coverAspectRatio?:                   number;
  disableWatcher?:                     boolean;
  autoScanCronExpression?:             null;
  skipMatchingMediaWithAsin?:          boolean;
  skipMatchingMediaWithIsbn?:          boolean;
  audiobooksOnly?:                     boolean;
  epubsAllowScriptedContent?:          boolean;
  hideSingleBookSeries?:               boolean;
  onlyShowLaterBooksInContinueSeries?: boolean;
  metadataPrecedence?:                 string[];
  markAsFinishedPercentComplete?:      null;
  markAsFinishedTimeRemaining?:        number;
}