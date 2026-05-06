import { BillManager } from './BillManager';
import { OperationResult } from './UserManager';
import { BillItem } from '../models/BillModel';
import { dataService } from '../common/DataService';
import { BillConverter } from '../models/BillConverter';

const TAG = '[CloudDbCommon]'; // 保持相同的前缀方便搜索

export class SyncService {
  /**
   * 云端备份：将本地数据上传至云端[cite: 1, 2, 5]
   */
  async uploadLocalBills(userId: string): Promise<OperationResult<number>> {
    const startAt = Date.now();
    console.log(`${TAG} 同步任务开始 action=upload, userId=${userId}`);

    try {
      // 1. 获取本地数据[cite: 1]
      const localBills: BillItem[] = await dataService.getBillsByUserId(userId);
      console.log(`${TAG} 读取本地数据成功, count=${localBills.length}`);

      if (localBills.length === 0) {
        console.log(`${TAG} 同步跳过, reason=本地无数据`);
        return { success: true, message: '本地无数据需备份', data: 0 };
      }

      // 2. 转换模型[cite: 5]
      const cloudBills = localBills.map(item => BillConverter.toCloud(item));
      console.log(`${TAG} 模型转换完成，准备上传云端`);

      // 3. 批量同步到云端[cite: 2]
      const result = await BillManager.getInstance().syncBills(cloudBills);

      const costMs = Date.now() - startAt;
      if (result.success) {
        console.log(`${TAG} 同步任务成功, count=${result.data}, costMs=${costMs}ms`);
      } else {
        // 这里会直接打印出详细的错误原因[cite: 2]
        console.error(`${TAG} 同步任务失败, message=${result.message}, costMs=${costMs}ms`);
      }

      return result;
    } catch (err) {
      const costMs = Date.now() - startAt;
      const errorMsg = err instanceof Error ? err.message : JSON.stringify(err);
      console.error(`${TAG} 同步任务异常, costMs=${costMs}ms, error=${errorMsg}`);
      return { success: false, message: '备份异常: ' + errorMsg };
    }
  }

  /**
   * 从备份恢复：从云端拉取并存入本地[cite: 1, 2, 5]
   */
  async downloadCloudBills(userId: string): Promise<number> {
    console.log(`${TAG} 恢复任务开始 action=download, userId=${userId}`);
    try {
      // 1. 从云端获取账单[cite: 2]
      const cloudBills = await BillManager.getInstance().getBillsByUserId(userId);
      console.log(`${TAG} 拉取云端数据成功, count=${cloudBills.length}`);

      // 2. 遍历并存入本地[cite: 1, 5]
      for (const cloudBill of cloudBills) {
        const localBill = BillConverter.toLocal(cloudBill);
        await dataService.upsertBill(localBill);
      }

      console.log(`${TAG} 恢复任务完成`);
      return cloudBills.length;
    } catch (err) {
      const errorMsg = err instanceof Error ? err.message : JSON.stringify(err);
      console.error(`${TAG} 恢复任务失败, error=${errorMsg}`);
      return 0;
    }
  }
}