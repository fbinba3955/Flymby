import { SortType } from '../enum/SortType'

export interface ItemsBySortRequest {
  SortBy?: SortType
  SortOrder?: string
  ParentId?: string
  Limit?: number
  UserId?: string
  Fields?: string
  StartIndex?: number
  EnableImageTypes?: string
  EnableUserData?: boolean
  ImageTypeLimit?: number
  IncludeItemTypes?: string
}