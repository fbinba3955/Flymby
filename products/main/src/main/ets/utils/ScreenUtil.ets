import { display } from '@kit.ArkUI';
import { ScreenWidthHeightData } from '../viewmodel/common/ScreenWidthHeightData';

export class ScreenUtil {
  /**
   * 获取屏幕尺寸
   * @returns
   */
  static getScreenSize(): ScreenWidthHeightData | string {
    let displayClass: display.Display | null = null;
    try {
      displayClass = display.getDefaultDisplaySync()
      const data: ScreenWidthHeightData = {
        width: displayClass.width,
        height: displayClass.height,
        error: undefined
      }
      return data
    } catch (exception) {
      console.log('[公共方法] - 获取屏幕尺寸')
      console.error('[异常]' + JSON.stringify(exception))
      return {
        width: 0,
        height: 0,
        error: '[异常]' + JSON.stringify(exception)
      }
    }
  }
}