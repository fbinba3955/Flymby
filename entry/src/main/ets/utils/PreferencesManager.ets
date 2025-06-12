import { preferences, ValueType } from '@kit.ArkData';
import { BusinessError } from '@ohos.base';

export class PreferencesManager {
  dataPreferences: preferences.Preferences | null = null;

  constructor(context: Context) {
    console.warn("================ flymbyStore")
    let options: preferences.Options = { name: 'flymbyStore' };
    this.dataPreferences = preferences.getPreferencesSync(context, options);
  }

  has(key: string) {
    return this.dataPreferences?.hasSync(key)
  }

  put(key: string, value: ValueType) {
    this.dataPreferences?.putSync(key, value)
  }

  get(key: string, defaultValue: ValueType) {
    return this.dataPreferences?.getSync(key, defaultValue)
  }

  delete(key: string) {
    this.dataPreferences?.deleteSync(key)
  }

  flush() {
    this.dataPreferences?.flush((err: BusinessError) => {
      if (err) {
        console.error(`Failed to flush. Code:${err.code}, message:${err.message}`);
        return;
      }
      console.info('Succeeded in flushing.');
    })
  }
}