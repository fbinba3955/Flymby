import { LibraryItemModel } from "../data/LibraryItemModel";

export interface LibraryItemsResp {
  results?:        LibraryItemModel[];
  total?:          number;
  limit?:          number;
  page?:           number;
  sortDesc?:       boolean;
  mediaType?:      string;
  minified?:       boolean;
  collapseseries?: boolean;
  include?:        string;
  offset?:         number;
}
