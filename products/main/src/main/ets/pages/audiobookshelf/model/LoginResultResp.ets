export interface LoginResultResp {
  user?:                 User;
  userDefaultLibraryId?: string;
  serverSettings?:       ServerSettings;
  ereaderDevices?:       object[];
  Source?:               string;
}

export interface ServerSettings {
  id?:                              string;
  scannerFindCovers?:               boolean;
  scannerCoverProvider?:            string;
  scannerParseSubtitle?:            boolean;
  scannerPreferMatchedMetadata?:    boolean;
  scannerDisableWatcher?:           boolean;
  storeCoverWithItem?:              boolean;
  storeMetadataWithItem?:           boolean;
  metadataFileFormat?:              string;
  rateLimitLoginRequests?:          number;
  rateLimitLoginWindow?:            number;
  allowIframe?:                     boolean;
  backupPath?:                      string;
  backupSchedule?:                  boolean;
  backupsToKeep?:                   number;
  maxBackupSize?:                   number;
  loggerDailyLogsToKeep?:           number;
  loggerScannerLogsToKeep?:         number;
  homeBookshelfView?:               number;
  bookshelfView?:                   number;
  podcastEpisodeSchedule?:          string;
  sortingIgnorePrefix?:             boolean;
  sortingPrefixes?:                 string[];
  chromecastEnabled?:               boolean;
  dateFormat?:                      string;
  timeFormat?:                      string;
  language?:                        string;
  logLevel?:                        number;
  version?:                         string;
  buildNumber?:                     number;
  authLoginCustomMessage?:          null;
  authActiveAuthMethods?:           string[];
  authOpenIDIssuerURL?:             null;
  authOpenIDAuthorizationURL?:      null;
  authOpenIDTokenURL?:              null;
  authOpenIDUserInfoURL?:           null;
  authOpenIDJwksURL?:               null;
  authOpenIDLogoutURL?:             null;
  authOpenIDTokenSigningAlgorithm?: string;
  authOpenIDButtonText?:            string;
  authOpenIDAutoLaunch?:            boolean;
  authOpenIDAutoRegister?:          boolean;
  authOpenIDMatchExistingBy?:       null;
}

export interface User {
  id?:                              string;
  username?:                        string;
  email?:                           null;
  type?:                            string;
  token?:                           string;
  mediaProgress?:                   MediaProgress[];
  seriesHideFromContinueListening?: object[];
  bookmarks?:                       object[];
  isActive?:                        boolean;
  isLocked?:                        boolean;
  lastSeen?:                        number;
  createdAt?:                       number;
  permissions?:                     Permissions;
  librariesAccessible?:             object[];
  itemTagsSelected?:                object[];
  hasOpenIDLink?:                   boolean;
}

export interface MediaProgress {
  id?:                        string;
  userId?:                    string;
  libraryItemId?:             string;
  episodeId?:                 null;
  mediaItemId?:               string;
  mediaItemType?:             string;
  duration?:                  number;
  progress?:                  number;
  currentTime?:               number;
  isFinished?:                boolean;
  hideFromContinueListening?: boolean;
  ebookLocation?:             null;
  ebookProgress?:             number;
  lastUpdate?:                number;
  startedAt?:                 number;
  finishedAt?:                null;
}

export interface Permissions {
  download?:              boolean;
  update?:                boolean;
  delete?:                boolean;
  upload?:                boolean;
  accessAllLibraries?:    boolean;
  accessAllTags?:         boolean;
  accessExplicitContent?: boolean;
}
