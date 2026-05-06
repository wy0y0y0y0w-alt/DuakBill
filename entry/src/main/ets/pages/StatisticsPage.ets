import {
  ColorMain, ColorBg, ColorIncome, ColorExpense,
  ColorText, ColorSubText, ColorBorder, RadiusBig,
  ColorMainBg, ColorMainLight, GradientCard, ShadowCard,
  ColorCard
} from '../common/CommonStyle';
import { BillItem, BillStatistics } from '../models/BillModel';

// --- 接口定义（保留原样） ---
interface AngleRange { name: string; start: number; end: number; percent: string; }
interface Position { x: number | string; y: number | string; }
interface DailySum { day: string; amount: number; }

@Component
export struct StatisticsPage {
  @StorageLink('globalBills') @Watch('onDataUpdate') bills: BillItem[] = [];
  @StorageLink('globalBudget') budget: number = 3000
  @StorageLink('selectedMonth') @Watch('onDataUpdate') selectedMonth: string =
    `${new Date().getFullYear()}-${(new Date().getMonth() + 1).toString().padStart(2, '0')}`;

  @State isDrawing: boolean = false;
  @State showBubble: boolean = false;
  @State bubbleText: string = '';
  @State bubblePos: Position = { x: 0, y: 0 };

  private angleRanges: AngleRange[] = [];
  private pieContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private barContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));

  onDataUpdate() {
    this.refreshCharts();
  }

  private refreshCharts() {
    this.isDrawing = true;
    this.showBubble = false;
    setTimeout(() => {
      this.drawPieChart();
      this.drawBarChart();
      this.isDrawing = false;
    }, 400);
  }

  // --- 数据逻辑（保持原样） ---
  private getStats(): BillStatistics {
    let income: number = 0;
    let expense: number = 0;
    let categoryMap: Map<string, number> = new Map();

    this.bills.forEach((item: BillItem) => {
      if (item.date.includes(this.selectedMonth)) {
        if (item.isIncome) {
          income += item.amount;
        } else {
          expense += item.amount;
          categoryMap.set(item.category, (categoryMap.get(item.category) || 0) + item.amount);
        }
      }
    });
    return { income, expense, categoryMap };
  }

  private getTrendData(): DailySum[] {
    let result: DailySum[] = [];
    for (let i = 6; i >= 0; i--) {
      let d = new Date(this.selectedMonth + "-01");
      let isCurrentMonth = this.checkIsFuture();
      if (isCurrentMonth) {
        d = new Date();
        d.setDate(d.getDate() - i);
      } else {
        d.setMonth(d.getMonth() + 1);
        d.setDate(d.getDate() - (i + 1));
      }
      let dateStr = `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}-${d.getDate().toString().padStart(2, '0').slice(-2).padStart(2, '0')}`;
      // 修正：确保日期格式与数据一致
      const formattedDay = d.getDate().toString().padStart(2, '0');
      const formattedMonth = (d.getMonth() + 1).toString().padStart(2, '0');
      dateStr = `${d.getFullYear()}-${formattedMonth}-${formattedDay}`;

      let sum = 0;
      this.bills.forEach((bill: BillItem) => {
        if (!bill.isIncome && bill.date === dateStr) {
          sum += bill.amount;
        }
      });
      result.push({ day: `${d.getDate()}日`, amount: sum });
    }
    return result;
  }

  build() {
    Column() {
      // 顶部月份导航
      this.MonthPickerHeader()

      Stack() {
        if (this.getStats().categoryMap.size === 0 && !this.isDrawing) {
          this.EmptyState()
        } else {
          Scroll() {
            Column({ space: 16 }) {
              // 1. 核心收支卡片（渐变风）
              this.SummaryCard()

              // 2. 预算进度条（治愈风）
              this.BudgetCard()

              // 3. 支出饼图（带悬浮泡泡）
              Stack({ alignContent: Alignment.TopStart }) {
                this.PieChartCard()
                if (this.showBubble) {
                  Text(this.bubbleText)
                    .fontSize(11)
                    .fontColor(Color.White)
                    .padding(8)
                    .backgroundColor(Color.Grey)
                    .borderRadius(8)
                    .position({ x: this.bubblePos.x, y: this.bubblePos.y })
                    .hitTestBehavior(HitTestMode.None)
                }
              }

              // 4. 趋势分析
              this.TrendChartCard()

              // 5. 排行榜单
              this.RankAndMaxCard()
            }
            .padding({ left: 16, right: 16, bottom: 40 })
            .opacity(this.isDrawing ? 0.3 : 1)
            .animation({ duration: 300 })
          }
          .edgeEffect(EdgeEffect.Spring)
          .scrollBar(BarState.Off)
          .layoutWeight(1)
        }

        if (this.isDrawing) {
          LoadingProgress()
            .width(50)
            .height(50)
            .color(ColorMain)
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorBg)
    .onClick(() => { this.showBubble = false })
    .padding({ top: 40 })
  }

  // ===== UI 美化组件 =====

  @Builder MonthPickerHeader() {
    Row() {
      Image($r('app.media.Left_back')) // 假设您有此资源，否则用Text('◀')
        .width(24).height(24)
        .onClick(() => this.changeMonth(-1))

      Row() {
        Text(this.selectedMonth.split('-')[0] + '年')
          .fontSize(14).fontColor(ColorSubText)
        Text(this.selectedMonth.split('-')[1] + '月')
          .fontSize(22).fontWeight(FontWeight.Bold).fontColor(ColorText)
          .margin({ left: 4 })
        Image($r('app.media.chevron_down')) // 下拉小图标
          .width(12).height(12).margin({ left: 6 }).opacity(0.5)
      }
      .margin({ left: 20, right: 20 })
      .onClick(() => this.showMonthPicker())

      Image($r('app.media.Rigth_back'))
        .width(24).height(24)
        .opacity(this.checkIsFuture() ? 0.2 : 1)
        .onClick(() => {
          if (!this.checkIsFuture()) this.changeMonth(1)
        })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 20, bottom: 20 })
    .backgroundColor(Color.White)
  }

  @Builder EmptyState() {
    Column() {
      Image($r('app.media.NewLoge_qian')) // 鸭鸭Logo
        .width(120).height(120).margin({ bottom: 20 })
      Text('本月还没有账单记录哦')
        .fontSize(16).fontColor(ColorSubText)
      // Button('去记一笔')
      //   .backgroundColor(ColorMain).margin({ top: 20 })
      //   .borderRadius(20).padding({ left: 30, right: 30 })
    }
    .width('100%').height('100%').justifyContent(FlexAlign.Center)
  }

  @Builder SummaryCard() {
    Row() {
      this.StatItem('本月收入', '¥' + this.getStats().income.toFixed(1), ColorIncome)
      Column().width(1).height(40).backgroundColor(ColorBorder).opacity(0.5)
      this.StatItem('本月支出', '¥' + this.getStats().expense.toFixed(1), ColorExpense)
      Column().width(1).height(40).backgroundColor(ColorBorder).opacity(0.5)
      this.StatItem('本月结余', '¥' + (this.getStats().income - this.getStats().expense).toFixed(1), ColorText)
    }
    .width('100%')
    .padding({ top: 25, bottom: 25 })
    .linearGradient({ colors: [[GradientCard[0], 0], [GradientCard[1], 1.0]] })
    .borderRadius(RadiusBig)
    .shadow(ShadowCard)
  }

  @Builder StatItem(label: string, val: string, color: string) {
    Column() {
      Text(label).fontSize(12).fontColor(ColorSubText).margin({ bottom: 8 })
      Text(val).fontSize(17).fontWeight(FontWeight.Bold).fontColor(color)
    }.layoutWeight(1)
  }

  @Builder BudgetCard() {
    Column() {
      Row() {
        Row() {
          Circle({ width: 8, height: 8 }).fill(ColorMain).margin({ right: 8 })
          Text('预算剩余情况').fontSize(14).fontWeight(600).fontColor(ColorText)
        }
        Blank()
        Text(`${((this.getStats().expense / (this.budget || 1)) * 100).toFixed(1)}%`)
          .fontSize(13).fontColor(ColorSubText)
      }.width('100%').margin({ bottom: 15 })

      Stack({ alignContent: Alignment.Start }) {
        Rect().width('100%').height(14).fill(ColorBg).borderRadius(7)
        Rect()
          .width(`${Math.min(((this.getStats().expense / (this.budget || 1)) * 100), 100)}%`)
          .height(14)
          .linearGradient({
            colors: [['#FF9500', 0], ['#FF5E3B', 1]]  // 直接写颜色值
          })
          .borderRadius(7)
      }

      Text(this.getStats().expense > this.budget ? '哎呀，预算超支啦！' : '预算充足，鸭鸭夸你省钱～')
        .fontSize(11).fontColor(ColorSubText).margin({ top: 10 }).width('100%')
    }
    .width('100%').padding(20).backgroundColor(ColorCard).borderRadius(RadiusBig).shadow(ShadowCard)
  }

  @Builder PieChartCard() {
    Column() {
      Text('支出分类结构').fontSize(16).fontWeight(700).fontColor(ColorText).width('100%').margin({ bottom: 20 })
      Row() {
        Canvas(this.pieContext)
          .width(150).height(150)
          .onReady(() => { this.drawPieChart() })
          .onClick((e: ClickEvent) => this.handlePieClick(e))

        Column({ space: 14 }) {
          ForEach(Array.from(this.getStats().categoryMap.keys()).sort((a,b)=> (this.getStats().categoryMap.get(b)??0) - (this.getStats().categoryMap.get(a)??0)).slice(0, 4), (item: string) => {
            this.LegendItem(
              item,
              (((this.getStats().categoryMap.get(item) ?? 0) / (this.getStats().expense || 1)) * 100).toFixed(0) + '%',
              this.getCategoryColor(item)
            )
          })
        }.margin({ left: 25 }).layoutWeight(1).alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%').padding(24).backgroundColor(ColorCard).borderRadius(RadiusBig).shadow(ShadowCard)
  }

  @Builder TrendChartCard() {
    Column() {
      Row() {
        Text('最近7天趋势').fontSize(16).fontWeight(700).fontColor(ColorText)
        Blank()
        Text('单位:元').fontSize(10).fontColor(ColorSubText)
      }.width('100%').margin({ bottom: 20 })

      Canvas(this.barContext)
        .width('100%').height(160)
        .onReady(() => { this.drawBarChart() })
    }
    .width('100%').padding(24).backgroundColor(ColorCard).borderRadius(RadiusBig).shadow(ShadowCard)
  }

  @Builder RankAndMaxCard() {
    Column({ space: 16 }) {
      Row() {
        Image($r('app.media.hot')).width(20).height(20).margin({ right: 8 }) // 奖牌图标
        Text('支出排行 TOP3').fontSize(15).fontWeight(700).fontColor(ColorText)
      }.width('100%')

      ForEach(
        Array.from(this.getStats().categoryMap.entries())
          .sort((a: [string, number], b: [string, number]) => b[1] - a[1])
          .slice(0, 3),
        (item: [string, number], index: number) => {
          this.RankItem(
            index + 1,
            item[0],
            '¥' + item[1].toFixed(1),
            ((item[1] / (this.getStats().expense || 1)) * 100).toFixed(0) + '%'
          )
        }
      )

      Divider().color(ColorBg).strokeWidth(1)

      Row() {
        Column() {
          Text('单笔最大支出').fontSize(12).fontColor(ColorSubText)
          Text('¥ ' + this.getMaxSingleExpense().toFixed(1))
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor(ColorExpense).margin({ top: 4 })
        }.alignItems(HorizontalAlign.Start)

        Blank()

        Image($r('app.media.hot')) // 存钱罐图标
          .width(45).height(45).opacity(0.8)
      }.width('100%').padding({ top: 5 })
    }
    .width('100%').padding(20).backgroundColor(ColorCard).borderRadius(RadiusBig).shadow(ShadowCard)
  }

  // ===== 原逻辑（保持核心不动） =====

  private showMonthPicker() {
    DatePickerDialog.show({
      start: new Date('2024-01-01'),
      end: new Date(),
      selected: new Date(this.selectedMonth + "-01"),
      onAccept: (val: DatePickerResult) => {
        this.selectedMonth = `${val.year}-${(Number(val.month) + 1).toString().padStart(2, '0')}`;
        this.refreshCharts();
      }
    })
  }

  private changeMonth(step: number) {
    let d = new Date(this.selectedMonth + "-01");
    d.setMonth(d.getMonth() + step);
    this.selectedMonth = `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}`;
    this.refreshCharts();
  }

  private checkIsFuture(): boolean {
    const now = new Date();
    const current = `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}`;
    return this.selectedMonth >= current;
  }

  private handlePieClick(event: ClickEvent) {
    const x = event.x - 75;
    const y = event.y - 75;
    const dist = Math.sqrt(x * x + y * y);
    if (dist > 75 || dist < 10) {
      this.showBubble = false;
      return;
    }
    let angle = Math.atan2(y, x);
    if (angle < -Math.PI / 2) angle += 2 * Math.PI;
    const target = this.angleRanges.find(r => angle >= r.start && angle < r.end);
    if (target) {
      this.bubbleText = `${target.name} ${target.percent}`;
      this.bubblePos = { x: event.x - 20, y: event.y - 40 };
      this.showBubble = true;
    }
  }

  drawPieChart() {
    let ctx = this.pieContext;
    ctx.clearRect(0, 0, 150, 150);
    const stats = this.getStats();
    if (stats.expense === 0) return;
    let startAngle = -Math.PI / 2;
    this.angleRanges = [];
    Array.from(stats.categoryMap.entries()).forEach((item) => {
      let ratio = item[1] / stats.expense;
      let angle = ratio * Math.PI * 2;
      ctx.fillStyle = this.getCategoryColor(item[0]);
      ctx.beginPath();
      ctx.moveTo(75, 75);
      ctx.arc(75, 75, 65, startAngle + 0.03, startAngle + angle - 0.03); // 增加间隙感
      ctx.fill();
      this.angleRanges.push({ name: item[0], start: startAngle, end: startAngle + angle, percent: (ratio * 100).toFixed(0) + '%' });
      startAngle += angle;
    });
    // 画中心圆（镂空感）
    // ctx.fillStyle = ColorCard;
    // ctx.beginPath();
    // ctx.arc(75, 75, 35, 0, Math.PI * 2);
    // ctx.fill();
  }

  drawBarChart() {
    let ctx = this.barContext;
    const canvasWidth = 350;
    const canvasHeight = 160;
    ctx.clearRect(0, 0, canvasWidth, canvasHeight);

    const data = this.getTrendData();
    const maxVal = Math.max(...data.map(d => d.amount), 50);

    const barCount = data.length;
    const barWidth = 28;
    const spacing = (canvasWidth - 68) / barCount;
    const startX = 20;

    data.forEach((item, i) => {
      let barH = (item.amount / maxVal) * 90;
      let x = startX + i * spacing;
      let y = 135 - barH;

      ctx.fillStyle = i === barCount - 1 ? ColorMain : '#F0F0F0';
      this.fillRoundRect(ctx, x, y, barWidth, barH, 6);

      // 日期文字调大
      ctx.fillStyle = ColorSubText;
      ctx.font = '12px sans-serif';
      ctx.textAlign = 'center';
      const dayNum = item.day.split('/')[1] || item.day;
      ctx.fillText(dayNum, x + barWidth / 2, 155);

      if (item.amount > 0) {
        // 金额文字调大加粗
        ctx.fillStyle = ColorText;
        ctx.font = 'bold 12px sans-serif';
        ctx.fillText(item.amount.toFixed(0), x + barWidth / 2, y - 6);
      }
    });
  }

  // 辅助方法：画圆角矩形柱子
  private fillRoundRect(ctx: CanvasRenderingContext2D, x: number, y: number, w: number, h: number, r: number) {
    if (h < 5) { ctx.fillRect(x, y, w, h); return; }
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.lineTo(x + w, y + h);
    ctx.lineTo(x, y + h);
    ctx.lineTo(x, y);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.fill();
  }

  private getCategoryColor(cat: string): string {
    const colors = [ColorMain, '#FFD76A', '#34C759', '#FF6B6B', '#44BBFF', '#AF52DE'];
    let hash = 0;
    for (let i = 0; i < cat.length; i++) hash += cat.charCodeAt(i);
    return colors[hash % colors.length];
  }

  private getMaxSingleExpense(): number {
    let max = 0;
    this.bills.forEach(b => {
      if (!b.isIncome && b.date.includes(this.selectedMonth) && b.amount > max) max = b.amount;
    });
    return max;
  }

  @Builder LegendItem(name: string, per: string, color: string) {
    Row() {
      Circle({ width: 10, height: 10 }).fill(color).margin({ right: 10 })
      Text(name).fontSize(14).fontColor(ColorText).layoutWeight(1)
      Text(per).fontSize(13).fontWeight(600).fontColor(ColorSubText)
    }.width('100%')
  }

  @Builder RankItem(rank: number, name: string, amt: string, per: string) {
    Row() {
      Stack() {
        Circle({ width: 22, height: 22 }).fill(rank === 1 ? ColorMain : ColorBg)
        Text(rank.toString()).fontSize(12).fontWeight(FontWeight.Bold).fontColor(rank === 1 ? Color.White : ColorSubText)
      }.margin({ right: 15 })

      Text(name).fontSize(15).fontColor(ColorText).layoutWeight(1)

      Column() {
        Text(amt).fontSize(15).fontWeight(700).fontColor(ColorText)
        Text(per).fontSize(11).fontColor(ColorSubText).margin({ top: 2 })
      }.alignItems(HorizontalAlign.End)
    }.width('100%')
  }
}