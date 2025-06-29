// emby SortBy enum
export enum SortType {
  DateLastContentAdded = 'DateLastContentAdded', // 更新日期
  DateCreated = 'DateCreated', // 创建日期
  SortName = 'SortName', // 名称
  Filename = 'Filename', // 文件名
  CommunityRating = 'CommunityRating', // 评分
  Random = 'Random', // 随机
  // 首映日期
  ProductionYear = 'ProductionYear',
  // 出品年份
  PremiereDate = 'PremiereDate',
  // 官方分级
  OfficialRating = 'OfficialRating',
  // 影评人评分
  CriticRating = 'CriticRating',
  // 播放日期
  SeriesDatePlayed = 'SeriesDatePlayed',

  // 升降序
  升序 = 'Ascending',
  降序 = 'Descending',
}
