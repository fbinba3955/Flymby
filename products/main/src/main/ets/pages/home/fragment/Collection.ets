import NoContentView from '../../../view/NoContentView';

/**
 * 收藏页面
 */
@Component
struct Collection {

  build() {
    Column(){
      NoContentView({
        content: $r('app.string.no_collection'),
        showButton: false,
        buttonText: $r('app.string.goto_select'),
      })
    }
    .width('100%')
    .height('100%')
  }
}

export default Collection;