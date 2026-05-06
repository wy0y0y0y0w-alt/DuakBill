import { cloudDatabase } from '@kit.CloudFoundationKit';
import { bills } from '../models/bills';
import { CloudDbCommon } from './CloudDbCommon';
import { OperationResult } from './UserManager';

export class BillManager {
  private static instance: BillManager;
  private db: CloudDbCommon;
  private readonly OBJECT_NAME = 'bills';

  private constructor() {
    // 初始化云数据库 Zone 名称为 "Duck"[cite: 2, 5]
    this.db = new CloudDbCommon('Duck');
  }

  public static getInstance(): BillManager {
    if (!BillManager.instance) {
      BillManager.instance = new BillManager();
    }
    return BillManager.instance;
  }

  /**
   * 生成唯一账单 ID
   */
  private generateBillId(): string {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2, 8);
    return `bill_${timestamp}_${random}`;
  }

  /**
   * 新增或更新账单 (Upsert)
   */
  async saveBill(bill: bills): Promise<OperationResult<bills>> {
    try {
      if (!bill.id) {
        bill.id = this.generateBillId();
      }

      await this.db.upsertOne<bills>(this.OBJECT_NAME, bill);
      return { success: true, message: '账单保存成功', data: bill };
    } catch (error) {
      console.error('保存账单失败：', error);
      return { success: false, message: '保存失败：' + error.message };
    }
  }

  /**
   * 获取指定用户的所有账单 (按日期降序)
   * 对应索引: userIdDateIndex
   */
  async getBillsByUserId(userId: string): Promise<bills[]> {
    try {
      const query = new cloudDatabase.DatabaseQuery<bills>(bills)
        .equalTo('userId', userId)
        .orderByDesc('date');

      return await this.db.query<bills>(this.OBJECT_NAME, query);
    } catch (error) {
      console.error('查询账单失败：', error);
      return [];
    }
  }

  /**
   * 按月份查询用户账单 (例如 "2026-05")
   */
  async getBillsByMonth(userId: string, monthStr: string): Promise<bills[]> {
    try {
      const query = new cloudDatabase.DatabaseQuery<bills>(bills)
        .equalTo('userId', userId)
        .beginsWith('date', monthStr) // 匹配 "2026-05%"
        .orderByDesc('date');

      return await this.db.query<bills>(this.OBJECT_NAME, query);
    } catch (error) {
      console.error('按月查询账单失败：', error);
      return [];
    }
  }

  // 在 BillManager.ts 中添加
  async deleteAllCloudBills(userId: string): Promise<OperationResult> {
    try {
      // 1. 先查询出该用户的所有账单 ID
      const bills = await this.getBillsByUserId(userId);
      if (bills.length === 0) return { success: true, message: '无云端数据' };

      // 2. 批量删除（云数据库 deleteOne 支持传入对象数组进行批量删除）
      await this.db.deleteMany<bills>(this.OBJECT_NAME, bills);
      return { success: true, message: '云端账单已清空' };
    } catch (error) {
      return { success: false, message: '清空云端失败' };
    }
  }

  /**
   * 删除单条账单
   */
  async deleteBill(billId: string): Promise<OperationResult> {
    try {
      const toDelete = new bills();
      toDelete.id = billId;
      await this.db.deleteOne<bills>(this.OBJECT_NAME, toDelete);
      return { success: true, message: '账单已删除' };
    } catch (error) {
      console.error('删除账单失败：', error);
      return { success: false, message: '删除失败' };
    }
  }

  /**
   * 批量保存账单 (用于同步本地数据到云端)
   */
  async syncBills(billList: bills[]): Promise<OperationResult<number>> {
    try {
      const count = await this.db.upsertMany<bills>(this.OBJECT_NAME, billList);
      return { success: true, message: `成功同步 ${count} 条账单`, data: count };
    } catch (error) {
      console.error('批量同步失败：', error);
      return { success: false, message: '同步失败' };
    }
  }
}