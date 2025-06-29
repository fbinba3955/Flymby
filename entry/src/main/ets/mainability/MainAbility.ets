import { AbilityConstant, common, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { AppUtil, LogUtil } from '@pura/harmony-utils';

export default class MainAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    LogUtil.info('Ability onCreate');
    console.log('========= Ability onCreate');
  }

  init() {
    AppUtil.init(getContext(this) as common.UIAbilityContext);
    LogUtil.init(0x1010, 'Flymby', true);
  }

  onDestroy(): void {
    LogUtil.info('Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability.
    LogUtil.info('Ability onWindowStageCreate');
    this.init();
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        LogUtil.error('Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      LogUtil.info('Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources.
    LogUtil.info('Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground.
    LogUtil.info('Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background.
    LogUtil.info('Ability onBackground');
  }
}
