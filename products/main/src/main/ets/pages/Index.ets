import HomeTabsComponent from './home/component/HomeTabsComponent'

/**
 * Index is the entry of application and Here is a list showing three buttons,
 * click the button to jump to different pages.
 */
@Entry
@Component
struct Index {

  build() {
    Column() {
      HomeTabsComponent()
    }
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}