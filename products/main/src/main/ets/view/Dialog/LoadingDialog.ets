/**
 * 加载框组件
 */
import LoadingController from '../../controller/LoadingController'

@Component
struct LoadingDialog {
  LoadingController?: CustomDialogController
  @Prop canClose: boolean = true // 是否可以手动关闭
  loadingController: LoadingController = new LoadingController()

  aboutToAppear(): void {
    this.loadingController.open = this.open
    this.loadingController.close = this.close
  }

  @Builder
  LoadingView() {
    LoadingProgress()
  }

  open() {
    this.dialogController?.open()
  }

  close() {
    this.dialogController?.close()
  }

  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: this.LoadingView(),
    alignment: DialogAlignment.Center,
    onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
      console.info("reason=" + JSON.stringify(dismissDialogAction.reason))
      console.log("dialog onWillDismiss")
      if (dismissDialogAction.reason == DismissReason.PRESS_BACK) {
        if (this.canClose) {
          dismissDialogAction.dismiss()
        }
      }
      if (dismissDialogAction.reason == DismissReason.TOUCH_OUTSIDE) {
        if (this.canClose) {
          dismissDialogAction.dismiss()
        }
      }
    },
    offset: { dx: 0, dy: 0 }
  })

  build() {

  }
}

export default LoadingDialog