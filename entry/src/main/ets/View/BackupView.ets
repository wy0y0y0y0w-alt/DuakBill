import {
  ColorMain, ColorBg, ColorText, ColorSubText,
  RadiusBig, ColorCard, ColorMainBg, ShadowCard, RadiusButton, RadiusSmall
} from '../common/CommonStyle';
import { promptAction } from '@kit.ArkUI';
import { Storage } from '../common/StorageManager';
import { dataService } from '../common/DataService';
import { SyncService } from '../utils/SyncService';
import { BillItem } from '../models/BillModel';
import { PreferencesUtil } from '@pura/harmony-utils';
import { ExcelToolDialog } from '../components/ExcelToolDialog';

@Component
export struct BackupView {
  @StorageLink('globalBills') bills: BillItem[] = [];
  @State isLoading: boolean = false;
  @State lastSyncTime: string = '尚未备份';

  private syncService: SyncService = new SyncService();

  aboutToAppear(): void {
    // 加载上次同步时间
    this.loadLastSyncTime();
  }

  // 加载上次同步时间（修复类型错误）
  private loadLastSyncTime(): void {
    const savedTime = PreferencesUtil.getSync('lastSyncTime', '');
    if (savedTime && typeof savedTime === 'string' && savedTime.length > 0) {
      this.lastSyncTime = savedTime as string;
    } else {
      this.lastSyncTime = '尚未备份';
    }
  }

  // 保存同步时间
  private saveLastSyncTime(): void {
    const now: Date = new Date();
    const timeStr: string = `${now.getMonth() + 1}/${now.getDate()} ${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`;
    this.lastSyncTime = timeStr;
    PreferencesUtil.putSync('lastSyncTime', timeStr);
  }

  private excelDialogController: CustomDialogController = new CustomDialogController({
    builder: ExcelToolDialog({
      onSuccess: () => {
        // 导入成功后刷新账单列表
        this.loadBills();
        // 如果使用了 StorageLink，也可以更新全局状态
        AppStorage.setOrCreate('globalBills', this.bills);
      }
    }),
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    autoCancel: true
  });

  // 加载账单数据
  async loadBills() {
    const user = Storage.getUserInfo();
    if (user?.userId) {
      this.bills = await dataService.getBillsByUserId(user.userId);
    }
  }


  // 导出数据到本地
  private async exportDataToLocal(): Promise<void> {
    this.excelDialogController.open();
  }

  // 云端备份
  private async cloudBackup(): Promise<void> {
    const userInfo = Storage.getUserInfo();
    if (!userInfo || !userInfo.userId) {
      promptAction.showToast({ message: '请先登录' });
      return;
    }

    this.isLoading = true;
    promptAction.showToast({ message: '正在同步到云端...' });

    try {
      const result = await this.syncService.uploadLocalBills(userInfo.userId);

      if (result.success) {
        // 备份成功后保存同步时间
        this.saveLastSyncTime();
        promptAction.showToast({ message: `备份成功：已同步 ${result.data} 条数据` });
      } else {
        promptAction.showToast({ message: '备份失败：' + result.message });
      }
    } catch (error) {
      promptAction.showToast({ message: '备份异常，请检查网络' });
    } finally {
      this.isLoading = false;
    }
  }

  // 从备份恢复
  private async restoreFromBackup(): Promise<void> {
    const userInfo = Storage.getUserInfo();
    if (!userInfo || !userInfo.userId) {
      promptAction.showToast({ message: '请先登录' });
      return;
    }

    AlertDialog.show({
      title: '确认恢复',
      message: '恢复操作会从云端同步数据到本地，重复数据将自动更新。确定要恢复吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认恢复',
        fontColor: ColorMain,
        action: async () => {
          this.isLoading = true;
          promptAction.showToast({ message: '正在从云端恢复...' });

          try {
            const count = await this.syncService.downloadCloudBills(userInfo.userId);
            if (count >= 0) {
              // 恢复成功后也更新同步时间
              this.saveLastSyncTime();
              promptAction.showToast({ message: `恢复完成：共拉取 ${count} 条数据` });
              // 刷新全局状态
              this.bills = await dataService.getBillsByUserId(userInfo.userId);
            }
          } catch (error) {
            promptAction.showToast({ message: '恢复失败，请稍后重试' });
          } finally {
            this.isLoading = false;
          }
        }
      }
    });
  }

  // 清除所有本地数据
  private clearLocalData(): void {
    AlertDialog.show({
      title: '⚠️ 危险操作',
      message: '清除所有本地数据将无法恢复，确定要继续吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认清除',
        fontColor: '#FF3B30',
        action: async () => {
          this.isLoading = true;
          const userInfo = Storage.getUserInfo();
          if (userInfo?.userId) {
            try {
              await dataService.deleteAllBills(userInfo.userId);
              this.bills = [];
              // 清除后重置同步时间
              this.lastSyncTime = '尚未备份';
              PreferencesUtil.putSync('lastSyncTime', '');
              promptAction.showToast({ message: '已清除所有本地数据' });
            } catch (e) {
              promptAction.showToast({ message: '操作失败' });
            }
          }
          this.isLoading = false;
        }
      }
    });
  }

  build() {
    NavDestination(){
      Column() {
        // 顶部标题栏
        Row() {
          Image($r('app.media.Left_back'))
            .width(20)
            .margin({ right: 10 })
            .onClick(() => {
              Storage.getNavigation().pop({ result: { needRefresh: true } }, true);
            })

          Text('数据备份').fontSize(20).fontWeight(700).margin({ left: 16 }).fontColor(ColorText)
          Blank()
        }
        .width('100%')
        .padding({ top: 40, bottom: 20, left: 20, right: 20 })
        .backgroundColor(ColorBg)

        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(48)
              .height(48)
              .color(ColorMain)
            Text('正在努力处理中...')
              .fontSize(14)
              .fontColor(ColorSubText)
              .margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Scroll() {
            Column({ space: 16 }) {
              // 统计卡片
              Column() {
                Row() {
                  Column() {
                    Text('当前本地账单数')
                      .fontSize(12)
                      .fontColor(ColorSubText)
                    Text(this.bills.length.toString())
                      .fontSize(28)
                      .fontWeight(700)
                      .fontColor(ColorMain)
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)

                  Divider()
                    .vertical(true)
                    .height(40)
                    .margin({ left: 16, right: 16 })
                    .color(ColorBg)

                  Column() {
                    Text('上次同步时间')
                      .fontSize(12)
                      .fontColor(ColorSubText)
                    Text(this.lastSyncTime)
                      .fontSize(14)
                      .fontColor(this.lastSyncTime === '尚未备份' ? ColorSubText : ColorMain)
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
              }
              .width('100%')
              .padding(24)
              .backgroundColor(ColorCard)
              .borderRadius(RadiusBig)
              .shadow(ShadowCard)

              // 备份功能卡片
              Column({ space: 0 }) {
                this.ActionItem('📤', '导出数据到本地', '将账单数据生成JSON预览', () => {
                  this.exportDataToLocal();
                })

                Divider().margin({ left: 64, right: 16 }).color(ColorBg).opacity(0.6)

                this.ActionItem('☁️', '云端备份', '将本地数据安全备份至华为云', () => {
                  this.cloudBackup();
                })

                Divider().margin({ left: 64, right: 16 }).color(ColorBg).opacity(0.6)

                this.ActionItem('🔄', '从备份恢复', '从华为云拉取并覆盖本地数据', () => {
                  this.restoreFromBackup();
                })
              }
              .backgroundColor(ColorCard)
              .borderRadius(RadiusBig)
              .shadow(ShadowCard)

              // 危险操作卡片
              Column({ space: 0 }) {
                this.ActionItem('🗑️', '清除本地数据', '永久清除所有本地账单', () => {
                  this.clearLocalData();
                }, true)
              }
              .backgroundColor(ColorCard)
              .borderRadius(RadiusBig)
              .shadow(ShadowCard)

              // 提示信息
              Column({ space: 4 }) {
                Text('• 云端备份采用华为云加密存储，保护您的隐私。')
                Text('• 恢复操作会将云端数据与本地进行合并去重。')
                Text('• 导出功能目前仅支持数据结构化的逻辑预览。')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
              .margin({ top: 20, bottom: 40 })
              .padding({ left: 4 })

            }
            .padding({ left: 16, right: 16 })
          }
          .layoutWeight(1)
          .edgeEffect(EdgeEffect.Spring)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
    }.hideTitleBar(true)
  }

  @Builder ActionItem(icon: string, title: string, desc: string, onClick: () => void, isDanger: boolean = false) {
    Row() {
      Stack() {
        Circle({ width: 44, height: 44 }).fill(isDanger ? '#FFF2F2' : ColorBg)
        Text(icon).fontSize(20)
      }
      .margin({ right: 16 })

      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(600)
          .fontColor(isDanger ? '#FF3B30' : ColorText)
        Text(desc)
          .fontSize(12)
          .fontColor(ColorSubText)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('〉')
        .fontSize(14)
        .fontColor(isDanger ? '#FF3B30' : '#CCCCCC')
    }
    .width('100%')
    .height(80)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.Transparent)
    .onClick(onClick)
  }
}

@Builder
export function BackupViewBuilder() {
  BackupView()
}