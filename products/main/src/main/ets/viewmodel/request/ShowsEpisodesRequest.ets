/**
 * 获取剧集详情接口的参数
 * GET /emby/Shows/379081/Episodes?
 * UserId=0cdae1e91a354b819c99ad3c0ca13421
 * SeasonId=379081
 * Fields=BasicSyncInfo,CanDelete,CanDownload,CommunityRating,OfficialRating,PrimaryImageAspectRatio,ProductionYear
 * EnableUserData=true
 * HTTP/1.1
 */
export interface ShowsEpisodesRequest {
  ItemId: string
  UserId: string
  SeasonId: string
  Fields?: string
  EnableUserData: string
}