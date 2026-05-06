import { ChartPoint } from '../models/BillModel';

@Component
export struct CanvasComponent {
  @Prop points: ChartPoint[];
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Canvas(this.context)
      .width('100%')
      .height(300)
      .onReady((): void => {
        // 1. 清理画布
        this.context.clearRect(0, 0, 400, 300);

        // 2. 绘制简单柱状图
        for (let i: number = 0; i < this.points.length; i++) {
          let p: ChartPoint = this.points[i];
          let barWidth: number = 40;
          let spacing: number = 60;
          let x: number = 50 + (i * (barWidth + spacing));
          let height: number = p.value / 5; // 缩放比例

          // 绘制矩形
          this.context.fillStyle = p.color;
          this.context.fillRect(x, 250 - height, barWidth, height);

          // 绘制文字标注
          this.context.fillStyle = '#333333';
          this.context.fillText(p.label, x, 270);
          this.context.fillText(p.value.toString(), x, 240 - height);
        }
      })
  }
}