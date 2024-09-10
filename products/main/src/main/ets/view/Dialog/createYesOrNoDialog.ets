import { TipsDialog } from '@kit.ArkUI'
import { YesOrNoDialogParam } from '../../viewmodel/common/YesOrNoDialogParam'

const createYesOrNoDialog = (params: YesOrNoDialogParam) => {
  return new CustomDialogController({
    builder: TipsDialog({
      title: params.title,
      imageRes: $r('sys.media.ohos_ic_public_voice'),
      content: params.message,
      primaryButton: {
        value: params.noText,
        action: () => {
          params.noCallback()
        },
      },
      secondaryButton: {
        value: params.yesText,
        role: ButtonRole.ERROR,
        action: () => {
          params.yesCallback
        }
      },
      onCheckedChange: () => {
        console.info('Callback when the checkbox is clicked')
      }
    }),
  })
}

export default createYesOrNoDialog