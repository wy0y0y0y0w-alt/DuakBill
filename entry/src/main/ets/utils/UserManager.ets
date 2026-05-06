import { cloudDatabase } from '@kit.CloudFoundationKit';
import { UserInfo } from '../models/UserInfo';
import { CloudDbCommon } from './CloudDbCommon';
import { md5Hash } from './md5Hash';

// 定义操作结果接口
export interface OperationResult<T = void> {
  success: boolean;
  message: string;
  data?: T;
}

// 定义用户操作结果
export interface UserResult {
  success: boolean;
  message: string;
  user?: UserInfo;
}

// 用户更新信息接口
export interface UserUpdateInfo {
  nickName?: string;
  avatarUrl?: string;
}

// 错误类型接口
interface ErrorWithMessage {
  message: string;
}

export class UserManager {
  private static instance: UserManager;
  private db: CloudDbCommon;
  private currentUser: UserInfo | null = null;

  private constructor() {
    this.db = new CloudDbCommon('Duck');
  }

  public static getInstance(): UserManager {
    if (!UserManager.instance) {
      UserManager.instance = new UserManager();
    }
    return UserManager.instance;
  }

  private generateId(prefix: string): string {
    const timestamp: number = Date.now();
    const random: string = Math.random().toString(36).substring(2, 10);
    return `${prefix}_${timestamp}_${random}`;
  }

  async register(phoneNumber: string, password: string, nickName?: string): Promise<UserResult> {
    if (!phoneNumber || phoneNumber.trim().length === 0) {
      return { success: false, message: '手机号不能为空' };
    }
    if (!password || password.length < 6) {
      return { success: false, message: '密码长度不能少于6位' };
    }

    const exists: boolean = await this.checkUserExists(phoneNumber);
    if (exists) {
      return { success: false, message: '该手机号已注册' };
    }

    try {
      const encryptedPassword: string = await md5Hash(password);
      const now: Date = new Date();

      const user: UserInfo = new UserInfo();
      user.userId = this.generateId('user');
      user.authUid = this.generateId('auth');
      user.phoneNumber = phoneNumber;
      user.password = encryptedPassword;
      user.nickName = nickName || `用户_${phoneNumber.slice(-4)}`;
      user.avatarUrl ='app.media.user_de';
      user.userstatus = 1;
      user.registerTime = now;

      await this.db.upsertOne<UserInfo>('UserInfo', user);
      this.currentUser = user;

      return { success: true, message: '注册成功', user: user };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('注册失败：', err.message);
      return { success: false, message: '注册失败，请稍后重试' };
    }
  }

  async login(phoneNumber: string, password: string): Promise<UserResult> {
    if (!phoneNumber || phoneNumber.trim().length === 0) {
      return { success: false, message: '手机号不能为空' };
    }
    if (!password || password.length === 0) {
      return { success: false, message: '密码不能为空' };
    }

    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('phoneNumber', phoneNumber);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);

      if (users.length === 0) {
        return { success: false, message: '用户不存在' };
      }

      const user: UserInfo = users[0];
      const encryptedPassword: string = await md5Hash(password);

      if (user.password !== encryptedPassword) {
        return { success: false, message: '密码错误' };
      }
      if (user.userstatus !== 1) {
        return { success: false, message: '账号已被禁用' };
      }

      this.currentUser = user;
      return { success: true, message: '登录成功', user: user };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('登录失败：', err.message);
      return { success: false, message: '登录失败，请稍后重试' };
    }
  }

  async changePassword(phoneNumber: string, oldPassword: string, newPassword: string): Promise<OperationResult> {
    if (!newPassword || newPassword.length < 6) {
      return { success: false, message: '新密码长度不能少于6位' };
    }
    if (oldPassword === newPassword) {
      return { success: false, message: '新旧密码不能相同' };
    }

    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('phoneNumber', phoneNumber);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);

      if (users.length === 0) {
        return { success: false, message: '用户不存在' };
      }

      const user: UserInfo = users[0];
      const encryptedOldPassword: string = await md5Hash(oldPassword);

      if (user.password !== encryptedOldPassword) {
        return { success: false, message: '旧密码错误' };
      }

      const encryptedNewPassword: string = await md5Hash(newPassword);
      user.password = encryptedNewPassword;
      await this.db.upsertOne<UserInfo>('UserInfo', user);

      return { success: true, message: '密码修改成功' };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('修改密码失败：', err.message);
      return { success: false, message: '修改密码失败，请稍后重试' };
    }
  }

  async resetPassword(phoneNumber: string, newPassword: string): Promise<OperationResult> {
    if (!newPassword || newPassword.length < 6) {
      return { success: false, message: '新密码长度不能少于6位' };
    }

    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('phoneNumber', phoneNumber);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);

      if (users.length === 0) {
        return { success: false, message: '用户不存在' };
      }

      const user: UserInfo = users[0];
      const encryptedNewPassword: string = await md5Hash(newPassword);
      user.password = encryptedNewPassword;
      await this.db.upsertOne<UserInfo>('UserInfo', user);

      return { success: true, message: '密码重置成功' };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('重置密码失败：', err.message);
      return { success: false, message: '重置密码失败，请稍后重试' };
    }
  }

  async updateUserInfo(userId: string, updates: UserUpdateInfo): Promise<UserResult> {
    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('userId', userId);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);

      if (users.length === 0) {
        return { success: false, message: '用户不存在' };
      }

      const user: UserInfo = users[0];
      if (updates.nickName !== undefined) {
        user.nickName = updates.nickName;
      }
      if (updates.avatarUrl !== undefined) {
        user.avatarUrl = updates.avatarUrl;
      }

      await this.db.upsertOne<UserInfo>('UserInfo', user);

      if (this.currentUser?.userId === userId) {
        this.currentUser = user;
      }

      return { success: true, message: '更新成功', user: user };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('更新用户信息失败：', err.message);
      return { success: false, message: '更新失败，请稍后重试' };
    }
  }

  async getUserByPhone(phoneNumber: string): Promise<UserInfo | null> {
    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('phoneNumber', phoneNumber);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);
      return users.length > 0 ? users[0] : null;
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('查询用户失败：', err.message);
      return null;
    }
  }

  async getUserById(userId: string): Promise<UserInfo | null> {
    try {
      const query: cloudDatabase.DatabaseQuery<UserInfo> = new cloudDatabase.DatabaseQuery<UserInfo>(UserInfo)
        .equalTo('userId', userId);

      const users: UserInfo[] = await this.db.query<UserInfo>('UserInfo', query);
      return users.length > 0 ? users[0] : null;
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('查询用户失败：', err.message);
      return null;
    }
  }

  async checkUserExists(phoneNumber: string): Promise<boolean> {
    const user: UserInfo | null = await this.getUserByPhone(phoneNumber);
    return user !== null;
  }

  logout(): void {
    this.currentUser = null;
  }

  getCurrentUser(): UserInfo | null {
    return this.currentUser;
  }

  isLoggedIn(): boolean {
    return this.currentUser !== null;
  }

  async deleteUser(userId: string): Promise<OperationResult> {
    try {
      const toDelete: UserInfo = new UserInfo();
      toDelete.userId = userId;
      await this.db.deleteOne<UserInfo>('UserInfo', toDelete);

      if (this.currentUser?.userId === userId) {
        this.currentUser = null;
      }

      return { success: true, message: '删除成功' };
    } catch (error) {
      const err = error as ErrorWithMessage;
      console.error('删除用户失败：', err.message);
      return { success: false, message: '删除失败，请稍后重试' };
    }
  }
}
