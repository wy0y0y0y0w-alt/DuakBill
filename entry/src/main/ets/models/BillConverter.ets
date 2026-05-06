import { BillItem } from '../models/BillModel';
import { bills } from '../models/bills';

// BillConverter.ts 负责双向模型转换
export class BillConverter {
  static toCloud(local: BillItem): bills {
    const cloud = new bills();
    cloud.id = local.id.toString();
    cloud.amount = local.amount;
    cloud.category = local.category;
    cloud.note = local.note || '';
    cloud.date = typeof local.date === 'number'
      ? new Date(local.date).toISOString().split('T')[0]
      : local.date.toString();

    // 4. isIncome 是 number (0 或 1)
    cloud.isIncome = local.isIncome ? 1 : 0;

    cloud.userId = local.userId;

    return cloud;
  }

  static toLocal(cloud: bills): BillItem {
    return new BillItem(
      cloud.id,
      cloud.amount,
      cloud.category,
      cloud.note,
      cloud.date,
      cloud.isIncome,
      cloud.userId
    );
  }
}