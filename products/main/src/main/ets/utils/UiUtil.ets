import { promptAction, TipsDialog, window } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { resourceManager } from '@kit.LocalizationKit';
import { WidthHeightData } from '../viewmodel/common/WidthHeightData';

interface UiUtilsInterface {
  toast: Function,
  changeOrientation: Function
  setWindowNormal: Function
  getCurrentWindow: Function,
  isHorizontal: Function,
  getWindowWH: Function
}

// 通用的toast提示
const toast: (message: string) => void = (message: string) => {
  promptAction.showToast({
    message: message,
    duration: 3000,
  });
}

/**
 * 切换窗口显示模式
 */
const changeOrientation = (context: Context, isFullScreen: boolean, orientation: window.Orientation) => {
  // 调用该接口手动改变设备横竖屏状态（设置全屏模式，先强制横屏，再加上传感器模式）
  window.getLastWindow(context).then((lastWindow) => {
    if (isFullScreen === true) {
      // 设置窗口的布局是否为沉浸式布局
      lastWindow.setWindowLayoutFullScreen(true, () => {
        // 设置窗口全屏模式时导航栏、状态栏的可见模式
        lastWindow.setWindowSystemBarEnable([]);
        // 设置窗口的显示方向属性
        lastWindow.setPreferredOrientation(orientation);
      });
    } else {
      // 设置窗口的布局是否为沉浸式布局
      lastWindow.setWindowLayoutFullScreen(false, () => {
        // 设置窗口全屏模式时导航栏、状态栏的可见模式
        lastWindow.setWindowSystemBarEnable(["status", "navigation"]);
        // 设置窗口的显示方向属性
        lastWindow.setPreferredOrientation(orientation);
      });
    }
  });
}

// 设置窗口为普通模式，有任务栏导航栏
const setWindowNormal = (currentWindow: window.Window) => {
  currentWindow?.setWindowLayoutFullScreen(false)
  currentWindow?.setPreferredOrientation(window.Orientation.UNSPECIFIED)
  currentWindow?.setSpecificSystemBarEnabled("navigationIndicator", true)
  currentWindow?.setSpecificSystemBarEnabled("status", true)
}

const getCurrentWindow = (context: Context) => {
  const windowContext = context as common.UIAbilityContext
  return windowContext.windowStage.getMainWindowSync()
}

const getWindowWH = (windowClass: window.Window) => {
  //获取窗口属性
  let properties = windowClass.getWindowProperties();
  let rect = properties.windowRect;
  const widthHeightData: WidthHeightData = new WidthHeightData(rect.width, rect.height)
  return widthHeightData
}

// 是否是横屏
const isHorizontal = (context: Context) => {
  return context.resourceManager.getConfigurationSync().direction  === resourceManager.Direction.DIRECTION_VERTICAL
}


const UiUtils: UiUtilsInterface = {
  toast: toast,
  changeOrientation: changeOrientation,
  setWindowNormal: setWindowNormal,
  getCurrentWindow: getCurrentWindow,
  isHorizontal: isHorizontal,
  getWindowWH: getWindowWH,
}


export default UiUtils;