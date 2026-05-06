// 账单分类枚举
export enum BillType {
  FOOD = '餐饮',
  SHOPPING = '购物',
  TRANSPORT = '交通',
  SALARY = '工资',
  OTHER = '其他'
}

// 账单项数据类（匹配云数据库 bills 表）
export class BillItem {
  id: string = '';           // 账单ID（主键）
  amount: number = 0;        // 金额（数字类型）
  category: string = BillType.OTHER;  // 分类
  note: string = '';         // 备注
  date: string = '';         // 日期，格式: YYYY-MM-DD
  isIncome: number = 0;      // 0:支出, 1:收入（数字类型）
  userId: string = '';       // 所属用户ID

  constructor(id: string, amount: number, category: string, note: string, date: string, isIncome: number, userId: string) {
    this.id = id;
    this.amount = amount;
    this.category = category;
    this.note = note;
    this.date = date;
    this.isIncome = isIncome;
    this.userId = userId;
  }

  // 格式化金额显示
  getAmountFormatted(): string {
    return this.amount.toFixed(2);
  }
}

// 统计绘图数据类
export class ChartPoint {
  label: string = '';
  value: number = 0;
  color: string = '';

  constructor(label: string, value: number, color: string) {
    this.label = label;
    this.value = value;
    this.color = color;
  }
}

/**
 * 统计结果接口
 */
export interface BillStatistics {
  income: number;           // 总收入
  expense: number;          // 总支出
  categoryMap: Map<string, number>; // 分类支出映射 (类别名 -> 总金额)
}

/**
 * 用户信息接口
 */
export interface UserInfo {
  userId?: string;        // 用户ID
  authUid?: string;       // 认证ID
  phoneNumber?: string;   // 手机号
  password?: string;      // 密码
  nickName?: string;      // 昵称
  avatarUrl?: string;     // 头像URL
  userstatus?: number;    // 用户状态
  registerTime?: Date;    // 注册时间
}