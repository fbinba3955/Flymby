
export interface  GenresRequest {
  SortBy?: string,
  SortOrder?: string,
  ParentId?: string,
  Limit?: number,
  Recursive?: boolean,
  userId?: string,
  IncludeItemTypes?: string,
  Fields?: string,
  StartIndex?: number,
  EnableImageTypes?: string,
  ImageTypeLimit?: string,
}