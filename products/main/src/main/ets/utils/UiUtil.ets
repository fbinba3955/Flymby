import { promptAction, window } from '@kit.ArkUI';

interface UiUtilsInterface {
  toast: Function,
  changeOrientation: Function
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

const getCurrentWindowOrientation = (context: Context) => {
  window.getLastWindow(context).then((lastWindow) => {

  });
}


const UiUtils: UiUtilsInterface = {
  toast: toast,
  changeOrientation: changeOrientation,
}

export default UiUtils;