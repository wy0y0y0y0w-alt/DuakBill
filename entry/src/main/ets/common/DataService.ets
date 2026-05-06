import { relationalStore } from '@kit.ArkData';
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { BillItem } from '../models/BillModel';
import { CategoryItem, ICategory } from '../models/CategoryModel';


export class DataService {
  private rdbStore: relationalStore.RdbStore | null = null;
  private pref: preferences.Preferences | null = null;

  // 数据库配置
  private readonly STORE_CONFIG: relationalStore.StoreConfig = {
    name: 'AccountDuck.db',
    securityLevel: relationalStore.SecurityLevel.S1
  };

  // 初始化数据库与首选项
  async init(context: common.Context) {
    // 账单表建表语句
    const SQL_CREATE_BILLS = `CREATE TABLE IF NOT EXISTS bills (
      id TEXT PRIMARY KEY,
      amount REAL,
      category TEXT,
      note TEXT,
      date TEXT,
      isIncome INTEGER,
      userId TEXT
    )`;

    // 分类表建表语句（添加 userId 字段用于用户分区）
    const SQL_CREATE_CATEGORIES = `CREATE TABLE IF NOT EXISTS categories (
      id TEXT PRIMARY KEY,
      name TEXT,
      icon TEXT,
      color TEXT,
      isIncome INTEGER,
      sortOrder INTEGER,
      userId TEXT DEFAULT ''
    )`;

    // 1. 获取 RdbStore
    this.rdbStore = await relationalStore.getRdbStore(context, this.STORE_CONFIG);

    // 2. 执行建表
    await this.rdbStore.executeSql(SQL_CREATE_BILLS);
    await this.rdbStore.executeSql(SQL_CREATE_CATEGORIES);

    // 3. 获取首选项
    this.pref = await preferences.getPreferences(context, 'DuckSettings');

    // 4. 首次启动检查并初始化默认分类
    await this.checkAndInitDefaultCategories();
  }

  /**
   * 检查分类表是否有数据，若无则插入预设分类（系统分类，userId 为空）
   */
  private async checkAndInitDefaultCategories() {
    if (!this.rdbStore) return;

    let predicates = new relationalStore.RdbPredicates('categories');
    let resultSet = await this.rdbStore.query(predicates);

    if (resultSet && resultSet.rowCount <= 0) {
      const defaultCategories: ICategory[] = [
        { id: 'c1', name: '餐饮', icon: '🍔', color: '#FF9500', isIncome: 0, sortOrder: 1, userId: '' },
        { id: 'c2', name: '购物', icon: '🛍️', color: '#AF52DE', isIncome: 0, sortOrder: 2, userId: '' },
        { id: 'c3', name: '交通', icon: '🚗', color: '#007AFF', isIncome: 0, sortOrder: 3, userId: '' },
        { id: 'c4', name: '娱乐', icon: '🎮', color: '#FF2D55', isIncome: 0, sortOrder: 4, userId: '' },
        { id: 'c5', name: '工资', icon: '💰', color: '#34C759', isIncome: 1, sortOrder: 1, userId: '' },
        { id: 'c6', name: '理财', icon: '📈', color: '#5856D6', isIncome: 1, sortOrder: 2, userId: '' },
        { id: 'c7', name: '红包', icon: '🧧', color: '#FF3B30', isIncome: 1, sortOrder: 3, userId: '' },
        { id: 'c8', name: '其他支出', icon: '📦', color: '#8E8E93', isIncome: 0, sortOrder: 99, userId: '' },
        { id: 'c9', name: '其他收入', icon: '📦', color: '#8E8E93', isIncome: 1, sortOrder: 99, userId: '' }
      ];

      for (const cat of defaultCategories) {
        const bucket: relationalStore.ValuesBucket = {
          'id': cat.id,
          'name': cat.name,
          'icon': cat.icon,
          'color': cat.color,
          'isIncome': cat.isIncome,
          'sortOrder': cat.sortOrder,
          'userId': cat.userId
        };
        await this.rdbStore.insert('categories', bucket);
      }
    }
    resultSet?.close();
  }

  // --- 账单 RDB 操作 ---
  async addBill(bill: BillItem) {
    const valueBucket: relationalStore.ValuesBucket = {
      'id': bill.id,
      'amount': bill.amount,
      'category': bill.category,
      'note': bill.note,
      'date': bill.date,
      'isIncome': bill.isIncome,
      'userId': bill.userId
    };
    await this.rdbStore?.insert('bills', valueBucket);
  }

  async deleteBill(id: string) {
    let predicates = new relationalStore.RdbPredicates('bills');
    predicates.equalTo('id', id);
    await this.rdbStore?.delete(predicates);
  }

  async getBillsByUserId(userId: string): Promise<BillItem[]> {
    if (!this.rdbStore) return [];

    let predicates = new relationalStore.RdbPredicates('bills');
    predicates.equalTo('userId', userId);
    predicates.orderByDesc('date');

    let resultSet = await this.rdbStore.query(predicates);
    let list: BillItem[] = [];

    while (resultSet.goToNextRow()) {
      list.push(new BillItem(
        resultSet.getString(resultSet.getColumnIndex('id')),
        resultSet.getDouble(resultSet.getColumnIndex('amount')),
        resultSet.getString(resultSet.getColumnIndex('category')),
        resultSet.getString(resultSet.getColumnIndex('note')),
        resultSet.getString(resultSet.getColumnIndex('date')),
        resultSet.getLong(resultSet.getColumnIndex('isIncome')),
        resultSet.getString(resultSet.getColumnIndex('userId'))
      ));
    }

    resultSet.close();
    return list;
  }

  async getBillsByUserIdAndMonth(userId: string, month: string): Promise<BillItem[]> {
    if (!this.rdbStore) return [];

    let predicates = new relationalStore.RdbPredicates('bills');
    predicates.equalTo('userId', userId);
    predicates.like('date', `${month}%`);
    predicates.orderByDesc('date');

    let resultSet = await this.rdbStore.query(predicates);
    let list: BillItem[] = [];

    while (resultSet.goToNextRow()) {
      list.push(new BillItem(
        resultSet.getString(resultSet.getColumnIndex('id')),
        resultSet.getDouble(resultSet.getColumnIndex('amount')),
        resultSet.getString(resultSet.getColumnIndex('category')),
        resultSet.getString(resultSet.getColumnIndex('note')),
        resultSet.getString(resultSet.getColumnIndex('date')),
        resultSet.getLong(resultSet.getColumnIndex('isIncome')),
        resultSet.getString(resultSet.getColumnIndex('userId'))
      ));
    }

    resultSet.close();
    return list;
  }

  async getAvailableYears(userId: string): Promise<string[]> {
    if (!this.rdbStore) return [];
    let resultSet = await this.rdbStore.querySql(
      "SELECT DISTINCT substr(date, 1, 4) as year FROM bills WHERE userId = ? ORDER BY year DESC",
      [userId]
    );
    let years: string[] = [];
    while (resultSet.goToNextRow()) {
      years.push(resultSet.getString(0));
    }
    resultSet.close();
    return years;
  }

  async getBillsByYear(year: string, userId?: string): Promise<BillItem[]> {
    if (!this.rdbStore) return [];

    let predicates = new relationalStore.RdbPredicates('bills');
    predicates.like('date', `${year}%`);
    if (userId) {
      predicates.equalTo('userId', userId);
    }
    predicates.orderByDesc('date');

    let resultSet = await this.rdbStore.query(predicates);
    let list: BillItem[] = [];

    while (resultSet.goToNextRow()) {
      list.push(new BillItem(
        resultSet.getString(resultSet.getColumnIndex('id')),
        resultSet.getDouble(resultSet.getColumnIndex('amount')),
        resultSet.getString(resultSet.getColumnIndex('category')),
        resultSet.getString(resultSet.getColumnIndex('note')),
        resultSet.getString(resultSet.getColumnIndex('date')),
        resultSet.getLong(resultSet.getColumnIndex('isIncome')),
        resultSet.getString(resultSet.getColumnIndex('userId'))
      ));
    }

    resultSet.close();
    return list;
  }

  // --- 分类 RDB 操作（支持用户分区）---
  /**
   * 获取分类列表
   * @param isIncome 收入/支出类型
   * @param userId 用户ID（可选，传入则返回系统分类+该用户的自定义分类）
   */
  // DataService.ts

  async getCategories(isIncome: boolean, userId: string = ''): Promise<CategoryItem[]> {
    if (!this.rdbStore) return [];

    let predicates = new relationalStore.RdbPredicates('categories');

    // 1. 筛选收入/支出类型
    predicates.equalTo('isIncome', isIncome ? 1 : 0);

    // 2. 核心修复：必须包裹在 beginWrap 中，否则 OR 逻辑会干扰 isIncome 的筛选
    predicates.and()
      .beginWrap()
      .equalTo('userId', '') // 始终包含系统默认分类
      .or()
      .equalTo('userId', userId) // 包含当前用户的自定义分类
      .endWrap();

    predicates.orderByAsc('sortOrder');

    let resultSet = await this.rdbStore.query(predicates);
    let list: CategoryItem[] = [];

    while (resultSet.goToNextRow()) {
      list.push(new CategoryItem(
        resultSet.getString(resultSet.getColumnIndex('id')),
        resultSet.getString(resultSet.getColumnIndex('name')),
        resultSet.getString(resultSet.getColumnIndex('icon')),
        resultSet.getString(resultSet.getColumnIndex('color')),
        resultSet.getLong(resultSet.getColumnIndex('isIncome')) === 1,
        resultSet.getString(resultSet.getColumnIndex('userId'))
      ));
    }
    resultSet.close();
    return list;
  }

  /**
   * 添加自定义分类
   * @param category 分类对象
   * @param userId 用户ID（用于区分不同用户的分类）
   */
  async addCategory(category: CategoryItem, userId?: string) {
    if (!this.rdbStore) return;

    const bucket: relationalStore.ValuesBucket = {
      'id': category.id,
      'name': category.name,
      'icon': category.icon,
      'color': category.color,
      'isIncome': category.isIncome ? 1 : 0,
      'sortOrder': 99,
      'userId': userId || category.userId || ''
    };

    try {
      await this.rdbStore.insert(
        'categories',
        bucket,
        relationalStore.ConflictResolution.ON_CONFLICT_REPLACE
      );
      console.info('分类保存成功（已处理潜在冲突）');
    } catch (error) {
      console.error('addCategory 插入失败:', JSON.stringify(error));
    }
  }

  /**
   * 删除分类（会将关联账单的分类改为默认分类）
   * @param id 要删除的分类ID
   * @param defaultCategoryId 默认分类ID
   * @param userId 用户ID（用于验证删除权限）
   */
  async deleteCategory(id: string, defaultCategoryId: string, userId?: string): Promise<boolean> {
    if (!this.rdbStore) return false;

    try {
      console.info(`[DataService] 开始删除分类: ${id}, 兜底: ${defaultCategoryId}, userId: ${userId}`);

      await this.rdbStore.beginTransaction();

      // 修改关联账单
      const updateBucket: relationalStore.ValuesBucket = {
        'category': defaultCategoryId
      };
      let billPredicates = new relationalStore.RdbPredicates('bills');
      billPredicates.equalTo('category', id);
      const updateCount = await this.rdbStore.update(updateBucket, billPredicates);
      console.info(`[DataService] 更新了 ${updateCount} 条账单的分类到 ${defaultCategoryId}`);

      // 删除分类
      let categoryPredicates = new relationalStore.RdbPredicates('categories');
      categoryPredicates.equalTo('id', id);
      if (userId) {
        categoryPredicates.and().equalTo('userId', userId);
      }
      const deleteCount = await this.rdbStore.delete(categoryPredicates);
      console.info(`[DataService] 删除了 ${deleteCount} 条分类`);

      await this.rdbStore.commit();
      console.info(`[DataService] 删除分类事务提交成功`);
      return true;
    } catch (error) {
      console.error(`[DataService] 删除分类失败: ${JSON.stringify(error)}`);
      await this.rdbStore.rollBack();
      return false;
    }
  }

  /**
   * 更新分类
   * @param category 分类对象
   * @param userId 用户ID（用于验证更新权限）
   */
  async updateCategory(category: CategoryItem, userId?: string): Promise<boolean> {
    if (!this.rdbStore) return false;

    const bucket: relationalStore.ValuesBucket = {
      'name': category.name,
      'icon': category.icon,
      'color': category.color,
      'isIncome': category.isIncome ? 1 : 0
    };

    let predicates = new relationalStore.RdbPredicates('categories');
    predicates.equalTo('id', category.id);
    if (userId) {
      predicates.and().equalTo('userId', userId);
    }

    try {
      await this.rdbStore.update(bucket, predicates);
      return true;
    } catch (error) {
      console.error('更新分类失败:', error);
      return false;
    }
  }

  async deleteAllBills(userId: string): Promise<boolean> {
    try {
      let predicates = new relationalStore.RdbPredicates('bills');
      predicates.equalTo('userId', userId);

      // 2. 仅执行本地数据库的 delete 操作
      if (this.rdbStore) {
        const rows = await this.rdbStore.delete(predicates);
        console.info(`[DataService] 本地清空成功，已从手机删除 ${rows} 条账单`);
        return true;
      }
      return false;
    } catch (err) {
      console.error(`[DataService] 本地清空失败: ${JSON.stringify(err)}`);
      return false;
    }
  }

  // --- 首选项操作 ---
  async setBudget(val: number) {
    await this.pref?.put('user_budget', val);
    await this.pref?.flush();
  }

  async getBudget(): Promise<number> {
    return (await this.pref?.get('user_budget', 3000)) as number;
  }

  async upsertBill(bill: BillItem) {
    if (!this.rdbStore) return;

    // 检查本地是否存在该 ID
    let predicates = new relationalStore.RdbPredicates('bills');
    predicates.equalTo('id', bill.id);
    let resultSet = await this.rdbStore.query(predicates);

    const bucket: relationalStore.ValuesBucket = {
      'id': bill.id,
      'amount': bill.amount,
      'category': bill.category,
      'note': bill.note,
      'date': bill.date,
      'isIncome': bill.isIncome,
      'userId': bill.userId
    };

    if (resultSet && resultSet.rowCount > 0) {
      await this.rdbStore.update(bucket, predicates);
    } else {
      await this.rdbStore.insert('bills', bucket);
    }
    resultSet?.close();
  }
}

export const dataService = new DataService();