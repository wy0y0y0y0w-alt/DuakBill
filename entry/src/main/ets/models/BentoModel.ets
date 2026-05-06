
export enum BentoSize {
  LARGE = 2, // 占2列
  MIDDLE = 1, // 占1列
  SMALL = 1  // 占1列但高度减半（逻辑体现为高度属性）
}

export class BentoCard {
  id: string;
  title: string;
  size: BentoSize;
  clickCount: number; // 用于算法排序
  order: number;      // 手动排序序号
  height: number;     // 动态高度

  constructor(id: string, title: string, size: BentoSize, order: number, height: number) {
    this.id = id;
    this.title = title;
    this.size = size;
    this.clickCount = 0;
    this.order = order;
    this.height = height;
  }
}