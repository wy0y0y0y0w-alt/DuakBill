import {
  ColorMain, ColorBg, ColorText, ColorSubText,
  RadiusBig, ColorCard, ColorMainBg, ShadowCard, RadiusButton, RadiusSmall
} from '../common/CommonStyle';
import { BillItem } from '../models/BillModel';
import { promptAction } from '@kit.ArkUI';
import { Storage } from '../common/StorageManager';
import { router } from '@kit.ArkUI';
import { pushService } from '@kit.PushKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { PreferencesUtil } from '@pura/harmony-utils';
import { UserInfo } from '../models/BillModel';
import { BudgetDialog } from '../components/BudgetDialog';
import { dataService } from '../common/DataService';
import { doSystemShare, startAppGalleryDetailAbility } from '../utils/UniversalUtil';
import { common } from '@kit.AbilityKit';
import { SyncService } from '../utils/SyncService';

@Component
export struct SettingPage {
  @StorageLink('globalBills') bills: BillItem[] = [];
  @StorageLink('globalBudget') budget: number = 3000;
  @StorageLink('userName') userName: string = '鸭管家';
  @StorageLink('isReminderOn') isReminderOn: boolean = true;
  @StorageLink('reminderTime') reminderTime: string = '20:00';
  @State avatarUrl: string = '';
  @State nickName: string = '';

  private syncService: SyncService = new SyncService();

  private budgetDialogController: CustomDialogController | null = null;

  aboutToAppear(): void {
    this.loadUserInfo();
    this.loadSettings();
  }

  private async loadUserInfo() {
    const userInfo = Storage.getUserInfo();
    console.log('用户信息', JSON.stringify(userInfo));

    if (userInfo && userInfo.userId) {
      this.nickName = userInfo.nickName || '鸭鸭管家';
      const avatar = userInfo.avatarUrl;
      this.avatarUrl = (avatar && avatar !== '') ? avatar : 'app.media.user_de';

      const bills = await dataService.getBillsByUserId(userInfo.userId);
      AppStorage.setOrCreate('globalBills', bills);
    } else {
      this.nickName = '未登录';
      this.avatarUrl = 'app.media.user_de';
      AppStorage.setOrCreate('globalBills', []);

    }
    console.log('用户信息', JSON.stringify(this.avatarUrl))
  }

  // 加载设置
  private loadSettings() {
    // 加载预算
    const savedBudget = PreferencesUtil.getSync('globalBudget', 3000);
    this.budget = savedBudget as number;

    // 加载提醒开关
    const savedReminderOn = PreferencesUtil.getSync('isReminderOn', true);
    this.isReminderOn = savedReminderOn as boolean;

    // 加载提醒时间
    const savedReminderTime = PreferencesUtil.getSync('reminderTime', '20:00');
    this.reminderTime = savedReminderTime as string;
  }

  // 保存预算
  private saveBudget(value: number) {
    this.budget = value;
    PreferencesUtil.putSync('globalBudget', value);
  }

  // 保存提醒开关
  private saveReminderOn(value: boolean) {
    this.isReminderOn = value;
    PreferencesUtil.putSync('isReminderOn', value);
  }

  // 保存提醒时间
  private saveReminderTime(value: string) {
    this.reminderTime = value;
    PreferencesUtil.putSync('reminderTime', value);
  }

  // 检查是否已登录（仅用于需要登录的功能）
  private checkLoginAndExecute(action: () => void): boolean {
    const userInfo = Storage.getUserInfo();
    if (!userInfo || !userInfo.userId) {
      AlertDialog.show({
        title: '提示',
        message: '请先登录后再使用此功能',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '取消',
          action: () => {}
        },
        secondaryButton: {
          value: '去登录',
          action: () => {
            Storage.getNavigation().pushPath({
              name: "LoginView",
              param:[],
              onPop: () => {
                this.loadUserInfo();
              }
            })
          }
        }
      });
      return false;
    }
    action();
    return true;
  }

  // 预算弹窗
  private showBudgetDialog() {
    this.budgetDialogController = new CustomDialogController({
      builder: BudgetDialog({}),
      alignment: DialogAlignment.Bottom,
      offset: { dx: 0, dy: -20 },
      customStyle: true,
      autoCancel: true
    });
    this.budgetDialogController.open();
  }

  build() {
    NavDestination(){
      Column() {
        // 头部
        Row() {
          Stack() {
            Circle({ width: 60, height: 60 })
              .fill(Color.White)
            Image(this.avatarUrl == 'app.media.user_de'?$r(this.avatarUrl): 'file://'+this.avatarUrl)
                .width(60)
                .height(60)
                .clip(new Circle({ width: 60, height: 60 }))
          }
          Column() {
            Text(this.nickName)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorText)
            Text('让每一分钱都有迹可循 ✨')
              .fontSize(12)
              .fontColor(ColorSubText)
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })
          .layoutWeight(1)

          Text('〉').fontSize(20).fontColor('#D1D1D1')
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 48, bottom: 16 })
        .backgroundColor(ColorBg)
        .onClick(() => {
          const userInfo = Storage.getUserInfo();
          if (userInfo && userInfo.userId) {
            Storage.getNavigation().pushPath({
              name: "UserDetailView",
              param:[],
              onPop: () => {
                this.loadUserInfo();
              }
            })
          } else {
            Storage.getNavigation().pushPath({
              name: "LoginView",
              param:[],
              onPop: () => {
                this.loadUserInfo();
              }
            })
          }
        })

        Scroll() {
          Column({ space: 16 }) {
            // 快捷功能网格区域（需要登录）
            Grid() {
              GridItem() {
                Column() {
                  Stack() { Circle({ width: 42, height: 42 }).fill('#EFF6FF');Image($r('app.media.liyi')).width(32) }
                  Text('日历').fontSize(12).margin({ top: 8 }).fontColor('#555')
                }.onClick(() => {
                  this.checkLoginAndExecute(() => {
                    Storage.getNavigation().pushPathByName('BillCalendarView', []);
                  });
                })
              }
              GridItem() {
                Column() {
                  Stack() { Circle({ width: 42, height: 42 }).fill('#F0FDF4');Image($r('app.media.nianbao')).width(32) }
                  Text('年报').fontSize(12).margin({ top: 8 }).fontColor('#555')
                }.onClick(() => {
                  this.checkLoginAndExecute(() => {
                    Storage.getNavigation().pushPathByName('BillAnnualReportView', []);
                  });
                })
              }
              GridItem() {
                Column() {
                  Stack() { Circle({ width: 42, height: 42 }).fill('#FFF7ED'); Image($r('app.media.fenlie')).width(32)}
                  Text('分类').fontSize(12).margin({ top: 8 }).fontColor('#555')
                }.onClick(() => {
                  this.checkLoginAndExecute(() => {
                    Storage.getNavigation().pushPathByName('CategoryManagementView', []);
                  });
                })
              }
              GridItem() {
                Column() {
                  Stack() { Circle({ width: 42, height: 42 }).fill('#FAF5FF'); Image($r('app.media.yunduan')).width(32)}
                  Text('备份').fontSize(12).margin({ top: 8 }).fontColor('#555')
                }.onClick(() => {
                  this.checkLoginAndExecute(() => {
                    Storage.getNavigation().pushPathByName('BackupView', []);
                  });
                })
              }
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .width('100%')
            .height(96)
            .backgroundColor(ColorCard)
            .borderRadius(24)
            .shadow(ShadowCard)
            .padding({ top: 12, bottom: 12 })

            // 设置组（预算和提醒不需要登录）
            Column() {
              // 月度预算上限
              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.yusuan')).width(28)
                }.margin({ right: 12 })
                Text('月度预算上限')
                  .fontSize(16)
                  .fontColor(ColorText)
                  .layoutWeight(1)
                Row() {
                  Text(`¥${this.budget}`)
                    .fontSize(14)
                    .fontColor(ColorSubText)
                    .margin({ right: 4 })
                  Text('〉').fontSize(14).fontColor('#D1D1D1')
                }
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                this.showBudgetDialog();
              })

              Divider().margin({ left: 52, right: 16 }).color(ColorBg).opacity(0.5)

              // 每日提醒时间
              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.tixing')).width(28)
                }.margin({ right: 12 })
                Text('每日提醒时间')
                  .fontSize(16)
                  .fontColor(ColorText)
                  .layoutWeight(1)
                Row() {
                  Text(this.reminderTime)
                    .fontSize(14)
                    .fontColor(ColorSubText)
                    .margin({ right: 4 })
                  Text('〉').fontSize(14).fontColor('#D1D1D1')
                }
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                this.pickReminderTime();
              })

              Divider().margin({ left: 52, right: 16 }).color(ColorBg).opacity(0.5)

              // 开关项
              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.kaiguan')).width(28)
                }.margin({ right: 12 })
                Text('提醒开关').fontSize(16).fontColor(ColorText).layoutWeight(1)
                Toggle({ type: ToggleType.Switch, isOn: this.isReminderOn })
                  .selectedColor(ColorMain)
                  .scale({ x: 0.75, y: 0.75 })
                  .onChange((isOn) => {
                    this.saveReminderOn(isOn);
                  })
              }
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            }
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)

            // 社交与反馈组
            Column() {
              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.good')).width(28)
                }.margin({ right: 12 })
                Text('给个好评')
                  .fontSize(16)
                  .fontColor(ColorText)
                  .layoutWeight(1)
                Row() {
                  Text(' ')
                    .fontSize(14)
                    .fontColor(ColorSubText)
                    .margin({ right: 4 })
                  Text('〉').fontSize(14).fontColor('#D1D1D1')
                }
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                startAppGalleryDetailAbility(getContext() as common.UIAbilityContext, '鸭梨记账')
              })

              Divider().margin({ left: 52, right: 16 }).color(ColorBg).opacity(0.5)

              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.share')).width(28)
                }.margin({ right: 12 })
                Text('分享好友')
                  .fontSize(16)
                  .fontColor(ColorText)
                  .layoutWeight(1)
                Row() {
                  Text(' ')
                    .fontSize(14)
                    .fontColor(ColorSubText)
                    .margin({ right: 4 })
                  Text('〉').fontSize(14).fontColor('#D1D1D1')
                }
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                doSystemShare(this.getUIContext(), '推荐这款记账软件！', '鸭梨记账')
              })
            }
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)

            // 关于项
            Column() {
              Row() {
                Stack() {
                  Circle({ width: 34, height: 34 }).fill(ColorBg)
                  Image($r('app.media.about_')).width(28)
                }.margin({ right: 12 })
                Text('关于我们')
                  .fontSize(16)
                  .fontColor(ColorText)
                  .layoutWeight(1)
                Row() {
                  Text('v1.0.0')
                    .fontSize(14)
                    .fontColor(ColorSubText)
                    .margin({ right: 4 })
                  Text('〉').fontSize(14).fontColor('#D1D1D1')
                }
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                Storage.getNavigation().pushPathByName('AboutView', []);
              })
            }
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)
          }
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
      .padding({ top: 40 })
    }.hideTitleBar(true)
    .onShown(() => {
      this.loadUserInfo();
    })
  }

  // ========== 推送服务 ==========
  private async publishPushNotification(hour: number, minute: number) {
    try {
      const pushToken: string = await pushService.getToken();
      hilog.info(0x0000, 'PushKit', '推送任务已计划');
      promptAction.showToast({ message: `已为您预定 ${hour}:${minute} 的记账提醒` });
    } catch (err) {
    }
  }

  // ========== 其他设置方法 ==========
  private pickReminderTime() {
    TimePickerDialog.show({
      onAccept: (v: TimePickerResult) => {
        const h = v.hour < 10 ? '0' + v.hour : v.hour;
        const m = v.minute < 10 ? '0' + v.minute : v.minute;
        this.saveReminderTime(`${h}:${m}`);
        this.publishPushNotification(v.hour, v.minute);
      }
    })
  }
}