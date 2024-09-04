import { webview } from '@kit.ArkWeb';
import StringUtil from '../../utils/StringUtil';
import LoadingDialogView from '../../view/Dialog/LoadingDialogView'

@Builder
export function WebViewPageBuilder(name: string, param: Object) {
  WebViewPage({ param: param as Record<string, Object> })
}

@Component
struct WebViewPage {
  @Builder
  WebView() {
    Web({ src: this.url, controller: this.controller })
      .javaScriptAccess(true)
      .geolocationAccess(true)
      .imageAccess(true)
      .onlineImageAccess(true)
      .domStorageAccess(true)
      .fileAccess(true)
      .mediaPlayGestureAccess(true)
      .mixedMode(MixedMode.Compatible)
      .onTitleReceive((event) => {
        if (event) {
          this.title = event.title
        }
      })
      .onProgressChange((event) => {
        if (event) {
          this.progressPercentage = event.newProgress
        }
      })
      .onHttpErrorReceive((event) => {
        if (event) {
          console.log('url:' + event.request.getRequestUrl());
          console.log('isMainFrame:' + event.request.isMainFrame());
          console.log('isRedirect:' + event.request.isRedirect());
          console.log('isRequestGesture:' + event.request.isRequestGesture());
          console.log('getResponseData:' + event.response.getResponseData());
          console.log('getResponseEncoding:' + event.response.getResponseEncoding());
          console.log('getResponseMimeType:' + event.response.getResponseMimeType());
          console.log('getResponseCode:' + event.response.getResponseCode());
          console.log('getReasonMessage:' + event.response.getReasonMessage());
          let result = event.request.getRequestHeader();
          console.log('The request header result size is ' + result.length);
          for (let i of result) {
            console.log('The request header key is : ' + i.headerKey + ' , value is : ' + i.headerValue);
          }
          let resph = event.response.getResponseHeader();
          console.log('The response header result size is ' + resph.length);
          for (let i of resph) {
            console.log('The response header key is : ' + i.headerKey + ' , value is : ' + i.headerValue);
          }
        }
      })
      // .onControllerAttached(() => {
      //   this.controller.loadUrl(this.url)
      // })
      .width("100%")
      .flexGrow(1)
      .layoutWeight(1)
  }

  build() {
    NavDestination() {
      Column() {
        if (!StringUtil.isNullStr(this.url)) {
          if (this.progressPercentage > 0 && this.progressPercentage < 100) {
            Progress({ value: this.progressPercentage, total: 100, type: ProgressType.Linear })
              .width("100%").height(2).backgroundColor($r('app.color.background_main'))
              .style({ strokeWidth: 2 })
          }
          this.WebView()
        }
      }
      .backgroundColor("#FFAAFF")
      .width("100%").height("100%")
    }.title(this.title)
    .onWillAppear(() => {
      this.url = this.param.url as string
    })
    .onAppear(() => {

    })
    .onShown(() => {

    })
  }

  param: Record<string, Object> = {}
  @State url: string = ""
  @State title: string = ""
  controller: webview.WebviewController = new webview.WebviewController()
  @State avoidMode: WebKeyboardAvoidMode = WebKeyboardAvoidMode.RESIZE_VISUAL;
  @Consume('navPathStack') navPathStack: NavPathStack;
  @State progressPercentage: number = 0
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView(),
    autoCancel: true,
    customStyle: true,
  })
}