import { AlertDialog } from '@kit.ArkUI'

const ContentDialog = new CustomDialogController({
  builder: AlertDialog({
    content: '这是一个Emby视频播放器',
    secondaryButton: {
      value: '确认',
      role: ButtonRole.NORMAL,
      action: () => {
        console.info('Callback when the second button is clicked')
      }
    },
  }),
});


export default ContentDialog;