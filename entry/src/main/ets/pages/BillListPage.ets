import {
  ColorMain, ColorMainBg, ColorBg, ColorCard, ColorIncome, ColorExpense,
  ColorText, ColorSubText, ColorBorder, RadiusSmall, RadiusBig, ShadowCard
} from '../common/CommonStyle';
import { dataService } from '../common/DataService';
import { AddBillDialog } from '../components/AddBillDialog';
import { BillItem } from '../models/BillModel';
import { DateUtils } from '../utils/DateUtils';
import { Storage } from '../common/StorageManager';
import { promptAction } from '@kit.ArkUI';
import { router } from '@kit.ArkUI';

@Component
export struct BillListPage {
  @StorageLink('globalBills') @Watch('calculateTotals') bills: BillItem[] = [];
  @StorageLink('selectedMonth') @Watch('calculateTotals') selectedMonth: string = DateUtils.getCurrentMonth();

  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State filterType: string = '全部';
  @State isAmountHidden: boolean = true;  // 默认隐藏金额

  deleteHandler: (id: string) => void = (id: string) => {};
  onAddClick: () => void = () => {};

  dialogController: CustomDialogController = new CustomDialogController({
    builder: AddBillDialog({}),
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -20 },
    customStyle: true,
    autoCancel: true
  })

  aboutToAppear() {
    this.calculateTotals();
  }

  // 检查是否已登录
  private checkLoginAndShowDialog(): boolean {
    const userInfo = Storage.getUserInfo();
    if (!userInfo || !userInfo.userId) {
      AlertDialog.show({
        title: '提示',
        message: '请先登录后再添加账单',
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

              }
            })
          }
        }
      });
      return false;
    }
    return true;
  }

  // 打开添加账单弹窗
  private openAddDialog() {
    if (this.checkLoginAndShowDialog()) {
      this.dialogController.open();
    }
  }

  calculateTotals() {
    let income = 0;
    let expense = 0;

    this.bills.forEach((bill: BillItem) => {
      if (bill.date.includes(this.selectedMonth)) {
        if (bill.isIncome) {
          income += bill.amount;
        } else {
          expense += bill.amount;
        }
      }
    });

    this.totalIncome = income;
    this.totalExpense = expense;
    console.info(`[BillList] 重新计算完成: 收入 ${income}, 支出 ${expense}`);
  }

  private getGroupedBills(): Map<string, BillItem[]> {
    let groups: Map<string, BillItem[]> = new Map();
    this.bills.forEach((item: BillItem) => {
      const isCorrectMonth = item.date.includes(this.selectedMonth);
      const matchType = (this.filterType === '全部') ||
        (this.filterType === '收入' && item.isIncome) ||
        (this.filterType === '支出' && !item.isIncome);

      if (isCorrectMonth && matchType) {
        if (!groups.has(item.date)) {
          groups.set(item.date, []);
        }
        groups.get(item.date)?.push(item);
      }
    });
    return groups;
  }

  async performDelete(id: string) {
    AlertDialog.show({
      title: '⚠️ 危险操作',
      message: '删除后无法恢复，建议先备份数据。确定要删除吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '去备份',
        action: () => {
          Storage.getNavigation().pushPath({
            name: "BackupView",
            param: []
          });
        }
      },
      secondaryButton: {
        value: '执意删除',
        fontColor: '#FF3B30',
        action: async () => {
          await dataService.deleteBill(id);
          this.bills = this.bills.filter(b => b.id !== id);
          this.deleteHandler(id);
          promptAction.showToast({ message: '已删除' });
        }
      }
    });
  }

  // 切换月份
  changeMonth(step: number) {
    const newMonth = DateUtils.changeMonthWithLimit(this.selectedMonth, step);
    if (newMonth !== this.selectedMonth) {
      animateTo({ duration: 200 }, () => {
        this.selectedMonth = newMonth;
      });
    }
  }

  // 显示月份选择器
  showMonthSelector() {
    const currentYear = DateUtils.getCurrentYear();
    const currentMonthNum = DateUtils.getCurrentMonthNumber();
    const selectedDate = new Date(parseInt(this.selectedMonth.split('-')[0]), parseInt(this.selectedMonth.split('-')[1]) - 1, 1);

    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(currentYear, currentMonthNum - 1, 1),
      selected: selectedDate,
      onAccept: (value: DatePickerResult) => {
        if (value.year !== undefined && value.month !== undefined) {
          const newMonth = `${value.year}-${String(value.month + 1).padStart(2, '0')}`;
          animateTo({ duration: 200 }, () => {
            this.selectedMonth = newMonth;
          });
        }
      }
    });
  }

  // 格式化月份显示 (YYYY年MM月)
  private formatMonthDisplay(monthStr: string): string {
    const parts = monthStr.split('-');
    if (parts.length >= 2) {
      return `${parts[0]}年${parts[1]}月`;
    }
    return monthStr;
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        this.HeaderCard()
        Row({ space: 12 }) {
          this.FilterButton('全部')
          this.FilterButton('收入')
          this.FilterButton('支出')
        }
        .width('92%')
        .margin({ top: 20, bottom: 10 })

        if (Array.from(this.getGroupedBills().keys()).length === 0) {
          this.EmptyStateView()
        } else {
          List() {
            ForEach(Array.from(this.getGroupedBills().keys()), (date: string) => {
              ListItemGroup({ header: this.DateHeader(date) }) {
                if (this.getGroupedBills().get(date)) {
                  ForEach(this.getGroupedBills().get(date)!, (item: BillItem) => {
                    ListItem() {
                      this.BillItemCell(item)
                    }
                    .swipeAction({ end: this.DeleteSwipeComponent(item.id) })
                    .margin({ bottom: 10 })
                  }, (item: BillItem) => item.id)
                }
              }
            }, (date: string) => date)
          }
          .width('92%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .sticky(StickyStyle.Header)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)

      Button({ type: ButtonType.Circle }) {
        Text('+').fontSize(32).fontColor(Color.White).fontWeight(FontWeight.Medium)
      }
      .width(56).height(56).backgroundColor(ColorMain)
      .margin({ right: 20, bottom: 30 })
      .shadow({ radius: 12, color: `${ColorMain}40`, offsetY: 6 })
      .onClick(() => {
        this.onAddClick();
        this.openAddDialog();  // 使用带登录检查的方法
      })
    }
    .padding({ top: 40 })
  }

  // 构建头部卡片
  @Builder HeaderCard() {
    Column() {
      // 月份选择器行
      Row() {
        // 左箭头
        Text('←')
          .fontSize(24)
          .fontWeight(500)
          .fontColor(ColorMain)
          .onClick(() => this.changeMonth(-1))

        // 月份显示 - 可点击选择
        Row() {
          Text(this.formatMonthDisplay(this.selectedMonth))
            .fontSize(18)
            .fontWeight(600)
            .fontColor(ColorText)
          Text('▼')
            .fontSize(12)
            .fontColor(ColorMain)
            .margin({ left: 6 })
        }
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor(ColorMainBg)
        .borderRadius(20)
        .onClick(() => this.showMonthSelector())

        // 右箭头
        Text('→')
          .fontSize(24)
          .fontWeight(500)
          .fontColor(this.selectedMonth === DateUtils.getCurrentMonth() ? ColorSubText : ColorMain)
          .onClick(() => this.changeMonth(1))

        Blank()

        Image($r('app.media.NewLoge_qian'))
          .width(80)
      }
      .width('100%')
      .margin({ bottom: 10 })

      // 结余部分
      Row() {
        Column() {
          Text(`${this.formatMonthDisplay(this.selectedMonth)} 结余`)
            .fontSize(13)
            .fontColor(ColorSubText)
            .margin({ bottom: 8 })

          Row() {
            if (this.isAmountHidden) {
              Text('****')
                .fontSize(32)
                .fontWeight(700)
                .fontColor(ColorText)
            } else {
              Text('¥ ' + (this.totalIncome - this.totalExpense).toFixed(2))
                .fontSize(32)
                .fontWeight(700)
                .fontColor(ColorText)
            }

            Image(this.isAmountHidden ? $r('app.media.ic_eye_close') : $r('app.media.ic_eye_open'))
              .width(22)
              .height(22)
              .margin({ left: 12 })
              .fillColor(ColorSubText)
              .onClick(() => {
                this.isAmountHidden = !this.isAmountHidden;
              })
          }
        }
        .alignItems(HorizontalAlign.Start)

        Blank()
      }
      .width('100%')

      // 收入和支出
      Row({ space: 40 }) {
        Column() {
          Text('月收入')
            .fontSize(11)
            .fontColor(ColorSubText)
            .margin({ bottom: 4 })

          if (this.isAmountHidden) {
            Text('****')
              .fontSize(16)
              .fontWeight(600)
              .fontColor(ColorIncome)
          } else {
            Text('¥' + (this.totalIncome ?? 0).toFixed(2))
              .fontSize(16)
              .fontWeight(600)
              .fontColor(ColorIncome)
          }
        }
        .alignItems(HorizontalAlign.Start)

        Column() {
          Text('月支出')
            .fontSize(11)
            .fontColor(ColorSubText)
            .margin({ bottom: 4 })

          if (this.isAmountHidden) {
            Text('****')
              .fontSize(16)
              .fontWeight(600)
              .fontColor(ColorExpense)
          } else {
            Text('¥' + (this.totalExpense ?? 0).toFixed(2))
              .fontSize(16)
              .fontWeight(600)
              .fontColor(ColorExpense)
          }
        }
        .alignItems(HorizontalAlign.Start)
      }
      .margin({ top: 25 })
    }
    .width('92%')
    .padding({right:24,left:24,bottom:24})
    .margin({ top: 16 })
    .backgroundColor(ColorCard)
    .borderRadius(RadiusBig)
    .shadow(ShadowCard)
  }

  @Builder FilterButton(type: string) {
    Text(type)
      .fontSize(13)
      .fontWeight(this.filterType === type ? 600 : 400)
      .fontColor(this.filterType === type ? Color.White : ColorSubText)
      .padding({ left: 20, right: 20, top: 8, bottom: 8 })
      .backgroundColor(this.filterType === type ? ColorMain : ColorMainBg)
      .borderRadius(20)
      .onClick(() => {
        animateTo({ duration: 200 }, () => { this.filterType = type; })
      })
  }

  @Builder DateHeader(date: string) {
    Row() {
      Text(DateUtils.formatFullDate(date))
        .fontSize(13)
        .fontWeight(600)
        .fontColor(ColorSubText)
    }
    .width('100%')
    .padding({ top: 15, bottom: 8 })
    .backgroundColor(ColorBg)
  }

  @Builder BillItemCell(item: BillItem) {
    Row() {
      Stack() {
        Circle({ width: 44, height: 44 })
          .fill(`${item.isIncome ? ColorIncome : ColorMain}15`)
        Text(item.category.substring(0, 1))
          .fontSize(20)
          .fontColor(item.isIncome ? ColorIncome : ColorMain)
      }
      .margin({ right: 16 })

      Column() {
        Text(item.note)
          .fontSize(15)
          .fontWeight(500)
          .fontColor(ColorText)
        Text(item.isIncome ? '收入' : '支出')
          .fontSize(11)
          .fontColor(ColorSubText)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text((item.isIncome ? '+' : '-') + item.amount.toFixed(2))
        .fontSize(17)
        .fontWeight(700)
        .fontColor(item.isIncome ? ColorIncome : ColorText)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(ColorCard)
    .borderRadius(RadiusSmall)
    .border({ width: 1, color: ColorBorder })
  }

  @Builder DeleteSwipeComponent(id: string) {
    Row() {
      Button() {
        Text('删除')
          .fontColor(Color.White)
          .fontSize(14)
          .fontWeight(600)
      }
      .width(80)
      .height(76)
      .backgroundColor(ColorExpense)
      .borderRadius({ topRight: RadiusSmall, bottomRight: RadiusSmall })
      .onClick(() => { this.performDelete(id); })
    }
    .padding({ left: 10 })
  }

  @Builder EmptyStateView() {
    Column() {
      Text('🍃')
        .fontSize(60)
        .margin({ bottom: 15 })
      Text('这里空空如也')
        .fontSize(15)
        .fontColor(ColorSubText)
        .margin({ bottom: 5 })
      Text('点击右下角开始记账吧')
        .fontSize(13)
        .fontColor('#D1D1D1')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
}