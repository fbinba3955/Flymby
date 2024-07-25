
@Component
struct Collection {

  build() {
    Column(){
      Image($r('app.media.demo1'))
        .autoResize(true)
    }
    .width('100%')
    .height('100%')
  }
}

export default Collection;