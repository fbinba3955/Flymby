/**
 * 剧集详情信息页面
 */
import router from '@ohos.router';
import { MediaRequest } from '../../../api/emby/MediaRequest';
import ResponseResult from '../../../api/ResponseResult';
import UiUtils from '../../../utils/UiUtil';
import { EpisodesRequest } from '../../../viewmodel/request/EpisodesRequest';


@Entry
@Component
struct EmbyEpisodeDetail {
  routerParams: Record<string, Object> = router.getParams() as Record<string, Object>; // 获取传递过来的参数对象
  @State itemId: string = this.routerParams['itemId'] as string
  @State userId: string = this.routerParams['userId'] as string

  aboutToAppear(): void {
    UiUtils.changeOrientation(getContext(this), 1)
    this.doGetDetail()
  }

  aboutToDisappear(): void {
    UiUtils.changeOrientation(getContext(this), 0)
  }

  async doGetDetail() {
    const params: EpisodesRequest = {
      userId: this.userId,
      itemId: this.itemId
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取详情失败")
      return
    }
  }

  build() {
    Column() {
      Image($r('app.media.setting_banner'))
        .width("100%")
    }
    .width("100%")
    .backgroundColor(Color.Orange)
    // 设置底部绘制延伸到导航条
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }
}