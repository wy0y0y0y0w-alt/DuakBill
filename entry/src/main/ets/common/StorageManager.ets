import { BillItem, UserInfo } from '../models/BillModel';
import { DateUtils } from '../utils/DateUtils';


class StorageManager {
  private static instance: StorageManager;

  // 私有构造函数
  private constructor() {
    this.initGlobalData();
  }

  // 单例获取
  public static getInstance(): StorageManager {
    if (!StorageManager.instance) {
      StorageManager.instance = new StorageManager();
    }
    return StorageManager.instance;
  }

  // 初始化全局数据
  private initGlobalData(): void {
    // 初始化账单列表

    if (!AppStorage.Has('globalBills')) {
      AppStorage.SetOrCreate('globalBills', []);
    }

    // 初始化选中月份（当前月份）
    if (!AppStorage.Has('selectedMonth')) {
      AppStorage.SetOrCreate('selectedMonth', DateUtils.getCurrentMonth());
    }

    // 初始化预算
    if (!AppStorage.Has('globalBudget')) {
      AppStorage.SetOrCreate('globalBudget', 3000);
    }

    // 初始化用户名
    if (!AppStorage.Has('userName')) {
      AppStorage.SetOrCreate('userName', '鸭鸭管家');
    }

    // 初始化提醒开关
    if (!AppStorage.Has('isReminderOn')) {
      AppStorage.SetOrCreate('isReminderOn', true);
    }

    // 初始化应用锁开关
    if (!AppStorage.Has('isAppLockOn')) {
      AppStorage.SetOrCreate('isAppLockOn', false);
    }
  }

  // 创建导航栈
  public createNavigation(): NavPathStack {
    let navPath: NavPathStack = AppStorage.Get('navPath') as NavPathStack;
    if (!navPath) {
      navPath = new NavPathStack();
      AppStorage.SetOrCreate('navPath', navPath);
    }
    return navPath;
  }

  // 获取导航栈
  public getNavigation(): NavPathStack {
    return AppStorage.Get('navPath') as NavPathStack || null;
  }

  // ========== 账单相关 ==========

  // 获取账单列表
  public getBills(): BillItem[] {
    return AppStorage.Get('globalBills') as BillItem[] || [];
  }

  // 设置账单列表
  public setBills(bills: BillItem[]): void {
    AppStorage.SetOrCreate('globalBills', bills);
  }

  // 添加账单
  public addBill(bill: BillItem): void {
    const bills: BillItem[] = this.getBills();
    bills.unshift(bill);
    this.setBills(bills);
  }

  // 删除账单
  public removeBill(id: string): void {
    const bills: BillItem[] = this.getBills();
    const newBills: BillItem[] = bills.filter((b: BillItem) => b.id !== id);
    this.setBills(newBills);
  }

  // ========== 月份相关 ==========

  // 获取选中月份
  public getSelectedMonth(): string {
    return AppStorage.Get('selectedMonth') as string || DateUtils.getCurrentMonth();
  }

  // 设置选中月份
  public setSelectedMonth(month: string): void {
    AppStorage.SetOrCreate('selectedMonth', month);
  }

  // 切换到上个月
  public prevMonth(): string {
    const currentMonth: string = this.getSelectedMonth();
    const newMonth: string = DateUtils.changeMonthWithLimit(currentMonth, -1);
    this.setSelectedMonth(newMonth);
    return newMonth;
  }

  // 切换到下个月
  public nextMonth(): string {
    const currentMonth: string = this.getSelectedMonth();
    const newMonth: string = DateUtils.changeMonthWithLimit(currentMonth, 1);
    this.setSelectedMonth(newMonth);
    return newMonth;
  }

  // 判断是否未来月份
  public isFutureMonth(): boolean {
    return DateUtils.isFutureMonth(this.getSelectedMonth());
  }

  // ========== 预算相关 ==========

  // 获取预算
  public getBudget(): number {
    return AppStorage.Get('globalBudget') as number || 3000;
  }

  // 设置预算
  public setBudget(budget: number): void {
    AppStorage.SetOrCreate('globalBudget', budget);
  }

  // ========== 用户相关 ==========

  // 获取用户名
  public getUserName(): string {
    return AppStorage.Get('userName') as string || '鸭鸭管家';
  }

  // 设置用户名
  public setUserName(name: string): void {
    AppStorage.SetOrCreate('userName', name);
  }

  // ========== 设置相关 ==========

  // 获取提醒开关状态
  public isReminderOn(): boolean {
    return AppStorage.Get('isReminderOn') as boolean || true;
  }

  // 设置提醒开关
  public setReminderOn(value: boolean): void {
    AppStorage.SetOrCreate('isReminderOn', value);
  }

  // 获取应用锁开关状态
  public isAppLockOn(): boolean {
    return AppStorage.Get('isAppLockOn') as boolean || false;
  }

  // 设置应用锁开关
  public setAppLockOn(value: boolean): void {
    AppStorage.SetOrCreate('isAppLockOn', value);
  }


  // 保存用户信息
  public saveUserInfo(userInfo: UserInfo | null): void {
    if (userInfo) {
      AppStorage.SetOrCreate('userInfo', userInfo);
      AppStorage.SetOrCreate('isLogin', true);
    } else {
      AppStorage.SetOrCreate('userInfo', null);
      AppStorage.SetOrCreate('isLogin', false);
    }
  }

  // 获取用户信息
  public getUserInfo(): UserInfo | null {
    return AppStorage.Get('userInfo') as UserInfo || null;
  }



  // ========== 工具方法 ==========

  // 清空所有数据
  public clearAllData(): void {
    AppStorage.SetOrCreate('globalBills', []);
    AppStorage.SetOrCreate('globalBudget', 3000);
    AppStorage.SetOrCreate('selectedMonth', DateUtils.getCurrentMonth());
    AppStorage.SetOrCreate('userName', '鸭鸭管家');
    AppStorage.SetOrCreate('isReminderOn', true);
    AppStorage.SetOrCreate('isAppLockOn', false);
  }
}

export const Storage = StorageManager.getInstance();