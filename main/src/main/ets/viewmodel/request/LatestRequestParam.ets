export interface LatestRequestParam {
  /**
   * Optional, include image information in output
   */
  EnableImages?: boolean | null;
  /**
   * Optional. The image types to include in the output.
   */
  EnableImageTypes?: string;
  /**
   * Optional, include user data
   */
  EnableUserData?: boolean | null;
  /**
   * Optional. Specify additional fields of information to return in the output. This allows
   * multiple, comma delimeted. Options: Chapters, DateCreated, Genres, HomePageUrl,
   * IndexOptions, MediaStreams, Overview, ParentId, Path, People, ProviderIds,
   * PrimaryImageAspectRatio, SortName, Studios, Taglines
   */
  Fields?: string;
  /**
   * Whether or not to group items into a parent container.
   */
  GroupItems?: boolean;
  /**
   * Optional, the max number of images to return, per image type
   */
  ImageTypeLimit?: number | null;
  /**
   * Optional. If specified, results will be filtered based on item type. This allows
   * multiple, comma delimeted.
   */
  IncludeItemTypes?: string;
  /**
   * Filter by items that are folders, or not.
   */
  IsFolder?: boolean | null;
  /**
   * Filter by items that are played, or not.
   */
  IsPlayed?: boolean | null;
  /**
   * Limit
   */
  Limit?: number;
  /**
   * Specify this to localize the search to a specific item or folder. Omit to use the root
   */
  ParentId?: string;
}