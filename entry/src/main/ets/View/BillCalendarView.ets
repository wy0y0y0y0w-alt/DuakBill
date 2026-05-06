import {
  ColorMain, ColorBg, ColorIncome, ColorExpense,
  ColorText, ColorSubText, ColorBorder, RadiusSmall, RadiusBig
} from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import { BillItem } from '../models/BillModel';

@Component
export struct BillCalendarView {
  @StorageLink('globalBills') bills: BillItem[] = [];
  @StorageLink('selectedMonth') selectedMonth: string = '2026-04';
  @State selectedDay: string = ''; // 用于保存用户选择的日期

  // --- 基础逻辑函数 ---
  private getDaysCount(): number {
    const parts = this.selectedMonth.split('-');
    if (parts.length < 2) return 30;
    return new Date(parseInt(parts[0]), parseInt(parts[1]), 0).getDate();
  }

  private getStartOffset(): number {
    const parts = this.selectedMonth.split('-');
    if (parts.length < 2) return 0;
    const firstDay = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, 1).getDay();
    return firstDay === 0 ? 6 : firstDay - 1;
  }

  private getDailySumValue(day: number): number {
    const dayStr = day.toString().padStart(2, '0');
    const fullDate = `${this.selectedMonth}-${dayStr}`;
    let sum = 0;
    for (let i = 0; i < this.bills.length; i++) {
      const b = this.bills[i];
      if (b.date === fullDate && !b.isIncome) {
        sum += (b.amount || 0);
      }
    }
    return sum;
  }

  private isToday(day: number): boolean {
    const today = new Date();
    const parts = this.selectedMonth.split('-');
    return today.getFullYear() === parseInt(parts[0]) &&
      today.getMonth() + 1 === parseInt(parts[1]) &&
      today.getDate() === day;
  }

  private handleDayClick(day: number): void {
    const dayStr = day.toString().padStart(2, '0');
    this.selectedDay = `${this.selectedMonth}-${dayStr}`;
  }

  private changeMonth(step: number): void {
    const parts = this.selectedMonth.split('-');
    const date = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1 + step, 1);
    this.selectedMonth = `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}`;
    this.setDefaultSelectedDay();
  }

  private setDefaultSelectedDay(): void {
    const today = new Date();
    const currentMonthStr = `${today.getFullYear()}-${(today.getMonth() + 1).toString().padStart(2, '0')}`;
    if (this.selectedMonth === currentMonthStr) {
      this.selectedDay = `${currentMonthStr}-${today.getDate().toString().padStart(2, '0')}`;
    } else {
      this.selectedDay = '';
    }
  }

  private getNumberArray(len: number): number[] {
    const res: number[] = [];
    for (let i = 0; i < len; i++) res.push(i);
    return res;
  }

  // --- 仿照您提供结构的辅助 Builder ---

  @Builder DateHeader(date: string) {
    Row() {
      Text(date + ' 账单明细')
        .fontSize(14)
        .fontWeight(600)
        .fontColor(ColorSubText)
    }
    .width('100%')
    .padding({ top: 12, bottom: 8, left: 4 })
    .backgroundColor(Color.White)
  }

  @Builder BillItemCell(item: BillItem) {
    Row() {
      Stack() {
        Circle({ width: 44, height: 44 }).fill(item.isIncome ? ColorIncome + '15' : ColorExpense + '10')
        Text(item.category.substring(0, 1))
          .fontSize(18)
          .fontColor(item.isIncome ? ColorIncome : ColorExpense)
          .fontWeight(600)
      }.margin({ right: 16 })

      Column({ space: 4 }) {
        Text(item.note || item.category).fontSize(15).fontWeight(500).fontColor(ColorText)
        Text(item.isIncome ? '存入账户' : '支出').fontSize(11).fontColor(ColorSubText)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)

      Text((item.isIncome ? '+' : '-') + item.amount.toFixed(2))
        .fontSize(17).fontWeight(700).fontColor(item.isIncome ? ColorIncome : ColorText)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#F7F8FA')
    .borderRadius(16)
  }

  // --- 核心列表部分：仿照提供的 List 结构 ---
  @Builder DateDetailCard() {
    if (this.selectedDay) {
      // 这里的逻辑结构完全仿照您的示例
      if (this.bills.filter(b => b.date === this.selectedDay).length === 0) {
        Column({ space: 10 }) {
          Text('🍃').fontSize(40).margin({ top: 40 })
          Text('当日暂无账单记录').fontColor(ColorSubText).fontSize(14)
        }.width('100%').justifyContent(FlexAlign.Center)
      } else {
        List() {
          ListItemGroup({ header: this.DateHeader(this.selectedDay) }) {
            ForEach(this.bills.filter(b => b.date === this.selectedDay), (item: BillItem) => {
              ListItem() {
                this.BillItemCell(item)
              }
              .margin({ bottom: 10 })
            }, (item: BillItem) => item.id)
          }
        }
        .width('100%') // 此处仿照示例使用 width('100%') 填充容器
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
        .scrollBar(BarState.Off)
        .sticky(StickyStyle.Header)
        .margin({ top: 10 })
      }
    }
  }

  aboutToAppear() {
    this.setDefaultSelectedDay();
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.Left_back'))
            .width(20)
            .onClick(() => {
              Storage.getNavigation().pop({ result: { needRefresh: true } }, true);
            })
          Text('日历账单')
            .fontSize(15)
            .fontColor(ColorText)
          Text()
        }.width('90%').justifyContent(FlexAlign.SpaceBetween).margin({bottom:10})
        // 1. 日历卡片容器
        Column() {
          // 月份控制栏
          Row() {
            Text('◀').fontSize(16).fontColor(ColorMain).width(36).height(36)
              .textAlign(TextAlign.Center).backgroundColor('#F0F2F5').borderRadius(18)
              .onClick(() => this.changeMonth(-1))

            Text(this.selectedMonth.replace('-', '年 ') + '月')
              .fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorText).layoutWeight(1).textAlign(TextAlign.Center)

            Text('▶').fontSize(16).fontColor(ColorMain).width(36).height(36)
              .textAlign(TextAlign.Center).backgroundColor('#F0F2F5').borderRadius(18)
              .onClick(() => this.changeMonth(1))
          }.width('100%').margin({ bottom: 20 })

          // 星期标头
          Row() {
            ForEach(['一', '二', '三', '四', '五', '六', '日'], (week: string, idx: number) => {
              Text(week).fontSize(12).fontColor(idx >= 5 ? ColorExpense : ColorSubText)
                .layoutWeight(1).textAlign(TextAlign.Center)
            }, (week: string) => week)
          }.width('100%').margin({ bottom: 12 })

          // 日历网格核心
          Grid() {
            ForEach(this.getNumberArray(this.getStartOffset()), (item: number) => {
              GridItem() { Text('').width('100%').height(48) }
            }, (item: number) => "empty_" + item)

            ForEach(this.getNumberArray(this.getDaysCount()), (item: number) => {
              GridItem() {
                Column() {
                  Text((item + 1).toString())
                    .fontSize(14)
                    .fontWeight((this.selectedDay === `${this.selectedMonth}-${(item + 1).toString().padStart(2, '0')}`) || this.isToday(item + 1) ? 700 : 400)
                    .fontColor(this.selectedDay === `${this.selectedMonth}-${(item + 1).toString().padStart(2, '0')}` ?
                      Color.White : (this.isToday(item + 1) ? ColorMain : ColorText))

                  if (this.getDailySumValue(item + 1) > 0) {
                    Text(`¥${this.getDailySumValue(item + 1).toFixed(0)}`)
                      .fontSize(9)
                      .fontColor(this.selectedDay === `${this.selectedMonth}-${(item + 1).toString().padStart(2, '0')}` ?
                        Color.White : ColorExpense)
                      .margin({ top: 2 })
                  }
                }
                .width('100%')
                .height(48)
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .backgroundColor(this.selectedDay === `${this.selectedMonth}-${(item + 1).toString().padStart(2, '0')}` ?
                  ColorMain : (this.isToday(item + 1) ? ColorMain + '15' : Color.Transparent))
                .onClick(() => this.handleDayClick(item + 1))
              }
            }, (item: number) => "day_" + item)
          }
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
          .rowsGap(4).columnsGap(4).width('100%').height(260)
        }
        .padding(16)
        .backgroundColor(Color.White)
        .borderRadius(RadiusBig)
        .shadow({ radius: 15, color: '#0A000000', offsetY: 4 })

        this.DateDetailCard()
      }
      .backgroundColor(ColorBg)
      .height('100%')
      .padding({ top: 40 ,left: 16, right: 16 })
    }
    .hideTitleBar(true)
  }
}

@Builder
export function BillCalendarViewBuilder() {
  BillCalendarView()
}