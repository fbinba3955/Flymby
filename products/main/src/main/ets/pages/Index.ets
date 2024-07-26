import HomeTabsComponent from './home/component/HomeTabsComponent'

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