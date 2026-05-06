import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { dataService } from '../common/DataService';
import { Storage } from '../common/StorageManager';
import { PreferencesUtil } from '@pura/harmony-utils';
import { UserInfo } from '../models/BillModel';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    try {
      // 1. 初始化数据库和服务
      await dataService.init(this.context);
      const budget = await dataService.getBudget();
      AppStorage.setOrCreate('userBudget', budget);
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 获取窗口并设置状态栏
    windowStage.getMainWindow().then(window => {
      // 隐藏状态栏
      windowStage.getMainWindow().then(windowStage=>{
        windowStage.setWindowLayoutFullScreen( true)
      })
      // 设置状态栏样式
      window.setWindowSystemBarProperties({
        // statusBarColor: '#ff000000',
        statusBarContentColor: '#ff0a0000',
      }).then(() => {
        console.log('状态栏属性设置成功');
      });
    });

    windowStage.loadContent('pages/LaunchPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}