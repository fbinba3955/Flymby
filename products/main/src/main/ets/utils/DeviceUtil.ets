import { window } from '@kit.ArkUI';
import { common, Context } from '@kit.AbilityKit';

export default class DeviceUtil {

  static cutoutAreaHeightFromTop: number = 0; // 刘海避让区域高度,从屏幕顶端开始计算 单位为vp

  // 获取顶部刘海非安全区域
  static async getWindowCutoutAvoidArea(context: Context): Promise<window.AvoidArea | null> {
    try {
      const mainWindow = await window.getLastWindow(context);
      const avoidAreaType = window.AvoidAreaType.TYPE_CUTOUT;
      const avoidArea = mainWindow.getWindowAvoidArea(avoidAreaType);
      // const height = avoidArea.topRect.height;
      DeviceUtil.cutoutAreaHeightFromTop = px2vp(avoidArea.topRect.height + avoidArea.topRect.top)
      return avoidArea
    } catch (e) {
      console.log('getWindowAvoidArea fail');
      return null
    }
  }

}