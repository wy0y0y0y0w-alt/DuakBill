import { BillItem, UserInfo } from '../models/BillModel';
import { BillListPage } from './BillListPage';
import { StatisticsPage } from './StatisticsPage';
import { SettingPage } from './SettingPage';
import { ColorBg, ColorCard, ColorMain, ColorSubText } from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import { dataService } from '../common/DataService';
import { DateUtils } from '../utils/DateUtils';
import { PreferencesUtil } from '@pura/harmony-utils';
import { router } from '@kit.ArkUI';

@Entry
@Component
struct Index {
  @StorageLink('globalBills') bills: BillItem[] = [];
  @StorageLink('globalBudget') budget: number = 3000
  @StorageLink('selectedMonth') selectedMonth: string = DateUtils.getCurrentMonth()
  @State currentIndex: number = 0;
  private isDataReady: boolean = false;

  async aboutToAppear(): Promise<void> {
    // 创建导航栈
    Storage.createNavigation();
    try {
      // 等待数据服务初始化完成
      if (!this.isDataReady) {
        // 延迟一下确保 Ability 中的初始化完成
        await this.waitForDataService();
      }
      // 从 Preferences 加载用户信息到 Storage
      const savedUserInfo = PreferencesUtil.getSync('UserInfo', null) as UserInfo | null;
      if (savedUserInfo && savedUserInfo.userId) {
        Storage.saveUserInfo(savedUserInfo);
      }

      const savedBudget = PreferencesUtil.getSync('globalBudget', 3000) as number;
      this.budget = savedBudget
      console.log('Index加载用户信息asd', JSON.stringify(savedUserInfo));

      // 加载用户数据
      await this.loadUserData();
      this.isDataReady = true;
    } catch (error) {
      console.error('Index初始化失败:', JSON.stringify(error));
    }
  }

  // 等待 dataService 初始化
  private async waitForDataService(): Promise<void> {
    let retries = 0;
    while (retries < 10) {
      // 尝试调用一个方法检查是否初始化
      const testResult = await dataService.getBudget();
      if (testResult !== undefined) {
        console.log('dataService 已就绪');
        return;
      }
      await this.delay(100);
      retries++;
    }
    console.log('Index dataService 未就绪，继续执行');
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  async onShown(): Promise<void> {
    // 每次页面显示时刷新数据
    await this.loadUserData();
  }

  async loadUserData(): Promise<void> {
    const userInfo = Storage.getUserInfo();
    console.log('Index加载用户信息', JSON.stringify(userInfo));

    if (userInfo && userInfo.userId) {
      try {
        // 已登录，加载账单
        const bills = await dataService.getBillsByUserId(userInfo.userId);
        console.log('Index加载用户账单信息', JSON.stringify(userInfo.userId));
        console.log('Index加载用户账单信息', JSON.stringify(bills));
        AppStorage.SetOrCreate('globalBills', bills);
      } catch (error) {
        console.error('Index加载账单失败:', JSON.stringify(error));
      }
    } else {
      // 未登录，清空账单
      AppStorage.SetOrCreate('globalBills', []);
    }
  }

  private get totalIncome(): number {
    return this.bills
      .filter(b => b.date.includes(this.selectedMonth) && b.isIncome)
      .reduce((sum, b) => sum + b.amount, 0);
  }

  private get totalExpense(): number {
    return this.bills
      .filter(b => b.date.includes(this.selectedMonth) && !b.isIncome)
      .reduce((sum, b) => sum + b.amount, 0);
  }

  @Builder
  TabBarItem(title: string, index: number, iconTrue: string, iconFalse: string) {
    Column({ space: 4 }) {
      Image($r(this.currentIndex == index ? iconTrue : iconFalse))
        .width(22)
        .height(22)
      Text(title)
        .fontSize(11)
        .fontColor(this.currentIndex === index ? ColorMain : ColorSubText)
    }
    .width(55)
    .height(55)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Navigation(Storage.getNavigation()) {
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          BillListPage({
            totalIncome: this.totalIncome,
            totalExpense: this.totalExpense,
            deleteHandler: (id: string) => {
              console.info('Bill deleted: ' + id);
            }
          })
        }.tabBar(this.TabBarItem('明细', 0, 'app.media.ming_true', 'app.media.ming_false'))

        TabContent() {
          StatisticsPage()
        }.tabBar(this.TabBarItem('统计', 1, 'app.media.tongji_true', 'app.media.tongji_false'))

        TabContent() {
          SettingPage()
        }.tabBar(this.TabBarItem('我的', 2, 'app.media.my_true', 'app.media.my_false'))
      }
      .layoutWeight(1)
      .barBackgroundColor(ColorCard)
      .barHeight(80)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .hideTitleBar(true)
    .width('100%')
    .height('100%')
    .backgroundColor(ColorBg)
  }
}