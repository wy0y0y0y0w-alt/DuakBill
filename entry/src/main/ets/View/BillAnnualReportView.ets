import {
  ColorMain, ColorBg, ColorIncome, ColorExpense,
  ColorText, ColorSubText, RadiusBig
} from '../common/CommonStyle';
import { dataService } from '../common/DataService';
import { Storage } from '../common/StorageManager';
import { BillItem } from '../models/BillModel';

interface CategoryRankItem {
  name: string;
  value: number;
}

@Component
struct BillAnnualReportView {
  // 1. 对接全局状态，确保数据一致性
  @StorageLink('globalBills') bills: BillItem[] = [];
  @State selectedYear: string = '2026';

  // 聚合状态数据
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State billCount: number = 0;
  @State maxSingleBill: BillItem | null = null;

  @State topCategories: CategoryRankItem[] = [];
  @State mostActiveMonth: string = '--';
  @State favoriteCategory: string = '--';
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadAnnualData();
  }

  /**
   * 核心逻辑：结合数据库与内存数据进行年度聚合计算
   */
  async loadAnnualData() {
    this.isLoading = true;

    // 1. 获取该年度所有账单
    // 优先从 dataService 获取，如果 globalBills 已加载也可以直接从 globalBills 过滤
    let annualBills = await dataService.getBillsByYear(this.selectedYear,Storage.getUserInfo()?.userId as string);
      console.log('账单：',JSON.stringify(annualBills))

    if (!annualBills || annualBills.length === 0) {
      this.isLoading = false;
      return;
    }

    // 2. 初始化计算变量
    this.billCount = annualBills.length;
    let income = 0;
    let expense = 0;
    let maxBill: BillItem = annualBills[0];

    // 月度频率统计 (Key: 月份, Value: 笔数)
    const monthMap = new Map<string, number>();
    // 分类金额统计 (Key: 分类名, Value: 总金额)
    const categoryMap = new Map<string, number>();

    annualBills.forEach(b => {
      // 统计收入支出
      if (b.isIncome) {
        income += b.amount;
      } else {
        expense += b.amount;
        // 统计支出分类排行
        categoryMap.set(b.category, (categoryMap.get(b.category) || 0) + b.amount);
      }

      // 寻找年度最大单笔支出
      if (!b.isIncome && b.amount >= maxBill.amount) {
        maxBill = b;
      }

      // 统计月份活跃度 (date 格式假设为 YYYY-MM-DD)
      const month = b.date.split('-')[1];
      monthMap.set(month, (monthMap.get(month) || 0) + 1);
    });

    // 3. 计算活跃月份
    let maxMonthCount = 0;
    monthMap.forEach((count, month) => {
      if (count > maxMonthCount) {
        maxMonthCount = count;
        this.mostActiveMonth = `${parseInt(month)}月`;
      }
    });

    // 4. 计算分类排行
    // 显式指定 map 的返回类型为 CategoryRankItem
    const sortedCategories: CategoryRankItem[] = Array.from(categoryMap.entries())
      .map((entry): CategoryRankItem => {
        return {
          name: entry[0],
          value: entry[1]
        };
      })
      .sort((a, b) => b.value - a.value);

    this.topCategories = sortedCategories.slice(0, 3);

    this.topCategories = sortedCategories.slice(0, 3); // 取前三名
    this.favoriteCategory = sortedCategories.length > 0 ? sortedCategories[0].name : '--';

    this.totalIncome = income;
    this.totalExpense = expense;
    this.maxSingleBill = maxBill;

    // 增加一点加载感
    setTimeout(() => { this.isLoading = false; }, 600);
  }

  @Builder ReportCard(title: string, subTitle?: string) {
    Column() {
      Row() {
        Text(title).fontSize(18).fontWeight(700).fontColor(ColorText)
        if (subTitle) {
          Text(subTitle).fontSize(12).fontColor(ColorSubText).margin({ left: 8 })
        }
      }.width('100%').margin({ bottom: 20 })
    }
  }

  build() {
    NavDestination(){
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [[ColorMain, 0.0], [ColorBg, 0.5], ['#FFFFFF', 1.0]]
          })

        if (this.isLoading) {
          Column({ space: 20 }) {
            LoadingProgress().width(60).color(ColorMain)
            Text('正在生成你的年度账单...').fontColor(ColorSubText).fontSize(14)
          }.justifyContent(FlexAlign.Center)
        } else {
          Column() {
            // 自定义顶部栏
            Row() {
              Image($r('app.media.Left_back'))
                .width(20)
                .margin({ right: 10 })
                .onClick(() => {
                  Storage.getNavigation().pop({ result: { needRefresh: true } }, true);
                })
              Text(`${this.selectedYear} 年度财务报告`).fontSize(20).fontWeight(700).fontColor(Color.White)
              Blank()
              Text(' ').fontSize(20).fontColor(Color.White) // 分享占位
            }
            .width('100%')
            .padding({ left: 20, right: 20, bottom: 20 })

            Scroll() {
              Column({ space: 16 }) {
                // 1. 年度总览卡片
                this.AnnualOverview()

                // 2. 消费排行卡片
                if (this.topCategories.length > 0) {
                  this.CategoryRanking()
                }

                // 3. 年度之最卡片
                this.AnnualAchievements()

                // 4. 温暖总结语
                this.AnnualSummary()

                Row().height(50)
              }
              .padding(16)
            }
            .layoutWeight(1)
            .edgeEffect(EdgeEffect.Spring)
          }
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 40 })
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [[ColorMain, 0.0], [ColorBg, 0.5], ['#FFFFFF', 1.0]]
      })
    }.hideTitleBar(true)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  @Builder AnnualOverview() {
    Column() {
      Text('这一年，你一共记录了').fontSize(14).fontColor(ColorSubText)
      Row() {
        Text(this.billCount.toString()).fontSize(52).fontWeight(900).fontColor(ColorMain)
        Text(' 笔生活').fontSize(16).fontColor(ColorText).margin({ bottom: 10, left: 5 })
      }.alignItems(VerticalAlign.Bottom).margin({ top: 10, bottom: 25 })

      Row({ space: 0 }) {
        Column() {
          Text('总支出').fontSize(12).fontColor(ColorSubText).margin({ bottom: 5 })
          Text(`¥${this.totalExpense.toFixed(2)}`).fontSize(20).fontWeight(800).fontColor(ColorExpense)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)

        Divider().vertical(true).height(30).color(ColorBg).margin({ left: 20, right: 20 })

        Column() {
          Text('总收入').fontSize(12).fontColor(ColorSubText).margin({ bottom: 5 })
          Text(`¥${this.totalIncome.toFixed(2)}`).fontSize(20).fontWeight(800).fontColor(ColorIncome)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }
    }
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(RadiusBig)
    .width('100%')
    .shadow({ radius: 20, color: '#10000000', offsetY: 10 })
  }

  @Builder CategoryRanking() {
    Column() {
      this.ReportCard('钱都花哪儿了？', '前三名支出分类')
      ForEach(this.topCategories, (item: CategoryRankItem, index: number) => {
        Row() {
          Text(`${index + 1}`).width(24).fontColor(index === 0 ? ColorMain : ColorSubText).fontWeight(800)
          Text(item.name).layoutWeight(1).fontSize(15).fontWeight(500)
          Text(`¥${item.value.toFixed(2)}`).fontWeight(700).fontColor(ColorText)
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
        .border({ width: { bottom: 1 }, color: '#F0F0F0' })
      })
    }
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(RadiusBig)
    .width('100%')
  }

  @Builder AnnualAchievements() {
    Column() {
      this.ReportCard('年度之最', '那些不经意的瞬间')
      Grid() {
        GridItem() {
          this.SmallAchievement('单笔最壕', `¥${this.maxSingleBill?.amount || 0}`, '💰')
        }
        GridItem() {
          this.SmallAchievement('记账最多', this.mostActiveMonth, '📅')
        }
        GridItem() {
          this.SmallAchievement('支出偏好', this.favoriteCategory, '✨')
        }
        GridItem() {
          this.SmallAchievement('结余金额', `¥${(this.totalIncome - this.totalExpense).toFixed(0)}`, '🧧')
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .height(180)
    }
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(RadiusBig)
    .width('100%')
  }

  @Builder SmallAchievement(title: string, value: string, icon: string) {
    Column({ space: 6 }) {
      Text(icon).fontSize(24)
      Text(title).fontSize(12).fontColor(ColorSubText)
      Text(value).fontSize(16).fontWeight(700).fontColor(ColorText).maxLines(1).textOverflow({overflow: TextOverflow.Ellipsis})
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#F7F8FA')
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder AnnualSummary() {
    Column() {
      Text('年度寄语').fontSize(18).fontWeight(800).margin({ bottom: 15 }).fontColor('#855C33')
      Text(`亲爱的鸭鸭：\n\n这一年你一共记录了 ${this.billCount} 笔生活点滴。其中 ${this.favoriteCategory} 是你的年度高频词，看来这一年你在这个领域投入了不少热情鸭！🦆\n\n${this.totalIncome > this.totalExpense ? '这一年你的结余很丰厚，真是一个理财小能手！' : '这一年开销不小，新的一年也要开源节流鸭！'}\n\n新年快乐，愿你的每一笔账单都写满幸福。`)
        .fontSize(15)
        .fontColor('#855C33')
        .lineHeight(26)
    }
    .padding(24)
    .backgroundColor('#FFF9E6')
    .borderRadius(RadiusBig)
    .width('100%')
    .border({ width: 1, color: '#FFE082' })
  }
}

@Builder
export function BillAnnualReportViewBuilder() {
  BillAnnualReportView()
}