import {
  ColorMain, ColorMainLight, ColorMainBg, ColorBg, ColorCard,
  ColorIncome, ColorExpense, ColorText, ColorSubText, ColorBorder,
  RadiusBig, RadiusSmall, RadiusButton, ShadowCard,
  ColorShadow
} from '../common/CommonStyle';
import { dataService } from '../common/DataService';
import { Storage } from '../common/StorageManager';
import { BillItem } from '../models/BillModel';
import { CategoryItem } from '../models/CategoryModel';
import { UserManager } from '../utils/UserManager';

@CustomDialog
export struct AddBillDialog {
  controller: CustomDialogController;

  // 1. 对接全局状态池，实现跨页面自动刷新
  @StorageLink('globalBills') bills: BillItem[] = [];

  @State amount: string = '';
  @State note: string = '';
  @State isIncome: number = 0;  // 0:支出, 1:收入

  // 2. 分类状态：默认选中第一个分类的名称
  @State selectedCategory: string = '餐饮';

  // --- 新增：动态分类列表状态 ---
  @State categoryList: CategoryItem[] = [];

  // --- 新增：日期状态，默认初始化为当前时间 ---
  @State selectedDate: Date = new Date();

  // --- 核心逻辑：从数据库刷新分类 ---
  async refreshCategories() {
    // ✅ 获取当前用户ID
    const userInfo = Storage.getUserInfo();
    const userId = userInfo?.userId || '';

    // ✅ 传入 userId，查询系统分类 + 用户自定义分类
    this.categoryList = await dataService.getCategories(this.isIncome === 1, userId);

    if (this.categoryList.length > 0) {
      this.selectedCategory = this.categoryList[0].name;
    }
  }

  // 组件初始化时加载分类
  async aboutToAppear() {
    await this.refreshCategories();
  }

  // --- 辅助方法：日期格式化 ---
  private formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  build() {
    Column({ space: 18 }) {
      // 标题
      Text('新账单 🦆')
        .fontSize(20)
        .fontWeight(600)
        .fontColor(ColorText)

      // 类型切换 (支出/收入)
      Row({ space: 10 }) {
        Stack() {
          // 底色槽 - 使用主题浅黄背景
          Row()
            .width(160).height(40)
            .backgroundColor(ColorMainBg)
            .borderRadius(20)

          // 滑块
          Row()
            .width(80).height(36)
            .backgroundColor(Color.White)
            .borderRadius(18)
            .shadow({ radius: 10, color: ColorShadow, offsetX: 0, offsetY: 2 })
            .offset({ x: this.isIncome === 1 ? 40 : -40, y: 0 })

          // 文字层
          Row() {
            Text('支出')
              .textAlign(TextAlign.Center).layoutWeight(1)
              .fontColor(this.isIncome === 0 ? ColorMain : ColorSubText)
              .fontWeight(this.isIncome === 0 ? 600 : 400)
              .onClick(() => {
                animateTo({ duration: 200, curve: Curve.FastOutSlowIn }, async () => {
                  this.isIncome = 0;
                  await this.refreshCategories();
                })
              })
            Text('收入')
              .textAlign(TextAlign.Center).layoutWeight(1)
              .fontColor(this.isIncome === 1 ? ColorIncome : ColorSubText)
              .fontWeight(this.isIncome === 1 ? 600 : 400)
              .onClick(() => {
                animateTo({ duration: 200, curve: Curve.FastOutSlowIn }, async () => {
                  this.isIncome = 1;
                  await this.refreshCategories();
                })
              })
          }.width(160)
        }
        .alignSelf(ItemAlign.Center)
        .margin({ bottom: 5 })
      }.width('100%').justifyContent(FlexAlign.Center)

      // 分类选择 - 横向滚动列表
      if (this.categoryList.length > 0) {
        List({ scroller: new Scroller(), space: 8 }) {
          ForEach(this.categoryList, (item: CategoryItem) => {
            ListItem() {
              Column() {
                Text(item.name)
                  .fontSize(14)
                  .fontColor(this.selectedCategory === item.name ? Color.White : ColorSubText)
              }
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .borderRadius(20)
              .backgroundColor(this.selectedCategory === item.name ? item.color : ColorMainBg)
              .onClick(() => {
                this.selectedCategory = item.name;
              })
            }
          }, (item: CategoryItem) => item.id)
        }
        .listDirection(Axis.Horizontal)  // 横向滚动
        .height(44)
        .width('100%')
        .scrollBar(BarState.Off)  // 隐藏滚动条
      }

      // --- 日期展示与手动修改入口 ---
      Row() {
        Text('账单时间')
          .fontSize(14)
          .fontColor(ColorSubText)
        Blank()
        Row() {
          Text(this.formatDate(this.selectedDate))
            .fontSize(14)
            .fontColor(ColorText)
            .fontWeight(500)
          Text(' 📅')
            .fontSize(14)
        }
        .padding({ left: 12, right: 10, top: 6, bottom: 6 })
        .backgroundColor(ColorMainBg)
        .borderRadius(RadiusSmall)
        .onClick(() => {
          DatePickerDialog.show({
            start: new Date("2020-1-1"),
            end: new Date("2100-12-31"),
            selected: this.selectedDate,
            onAccept: (value: DatePickerResult) => {
              const newDate = new Date();
              newDate.setFullYear(value.year, value.month, value.day);
              this.selectedDate = newDate;
            }
          })
        })
      }
      .width('100%')
      .padding({ left: 4, right: 4 })

      // 金额输入框
      TextInput({ placeholder: '0.00', text: this.amount })
        .type(InputType.Number)
        .fontSize(28)
        .fontWeight(700)
        .fontColor(this.isIncome === 1 ? ColorIncome : ColorMain)
        .textAlign(TextAlign.Center)
        .backgroundColor(ColorMainBg)
        .height(60)
        .borderRadius(RadiusSmall)
        .onChange(v => this.amount = v)

      // 备注输入
      TextInput({ placeholder: '写点备注吧...', text: this.note })
        .backgroundColor(Color.Transparent)
        .border({ width: { bottom: 1 }, color: ColorBorder })
        .fontColor(ColorText)
        .onChange(v => this.note = v)

      // 确定按钮
      Button('保存')
        .width('100%')
        .height(50)
        .backgroundColor(this.isIncome === 1 ? ColorIncome : ColorMain)
        .borderRadius(RadiusButton)
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(600)
        .onClick(async () => {
          if (this.amount && !isNaN(parseFloat(this.amount))) {
            const dateStr = this.formatDate(this.selectedDate);

            // 获取当前登录用户ID
            const currentUser = Storage.getUserInfo()
            const userId = currentUser?.userId || '';

            // 创建账单实例
            const newItem = new BillItem(
              `bill_${Date.now()}_${Math.random().toString(36).substring(2, 8)}`,
              parseFloat(this.amount),
              this.selectedCategory,
              this.note || (this.isIncome === 1 ? '存入' : '支出'),
              dateStr,
              this.isIncome,
              userId
            );

            await dataService.addBill(newItem);
            this.bills = [newItem, ...this.bills];
            this.controller.close();
          }
        })
    }
    .padding(24)
    .backgroundColor(ColorCard)
    .borderRadius(RadiusBig)
  }
}