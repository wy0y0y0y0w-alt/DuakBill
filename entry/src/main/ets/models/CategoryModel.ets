/**
 * 数据库交互接口
 * 用于约束数据库字段与初始化时的对象字面量
 */
export interface ICategory {
  id: string;
  name: string;
  icon: string;
  color: string;
  isIncome: number; // 数据库存储使用 0 或 1
  sortOrder: number;
  userId:string
}

/**
 * 业务逻辑类
 * 用于 UI 渲染和页面逻辑跳转
 */
export class CategoryItem {
  id: string;
  name: string;
  icon: string;
  color: string;
  isIncome: boolean;
  userId:string

  constructor(id: string, name: string, icon: string, color: string, isIncome: boolean, userId: string) {
    this.id = id;
    this.name = name;
    this.icon = icon;
    this.color = color;
    this.isIncome = isIncome;
    this.userId = userId;
  }

}
