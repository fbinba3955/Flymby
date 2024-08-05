import { promptAction } from '@kit.ArkUI';

interface UiUtilsInterface {
  toast: Function,
}

// 通用的toast提示
const toast: (message: string) => void = (message: string) => {
  promptAction.showToast({
    message: message,
    duration: 3000,
  });
}

const showLoading = () => {

}

const UiUtils: UiUtilsInterface = {
  toast: toast,
}

export default UiUtils;