import LoadingDialogView from '../../../view/Dialog/LoadingDialogView';
import MediaStoreAllComponent from '../component/MediaStoreAllComponent';

/**
 * 类型详情页
 * @param name
 * @param param
 */

@Builder
export function OneGenresDetailPageBuilder(name: string, param: Object) {
  OneGenresDetailPage({ param: param as Record<string, Object> })
}


@Component
struct OneGenresDetailPage {
  build() {
    NavDestination(){
      MediaStoreAllComponent({
        mParentId: this.param['ParentId'] as string,
        genresIds: this.param['genresIds'] as string
      })
    }
    .title(this.mTitle)
    .onWillAppear(() => {
      this.mTitle = this.param['Title'] as string
    })
  }

  @Consume('navPathStack') navPathStack: NavPathStack;
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })
  param: Record<string, Object> = {}

  @State mTitle: string = ''
}