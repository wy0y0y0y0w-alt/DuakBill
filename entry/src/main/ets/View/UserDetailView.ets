import {
  ColorMain,
  ColorBg,
  ColorText,
  ColorSubText,
  RadiusBig,
  ColorCard,
  ShadowCard,
  ColorMainBg
} from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import { promptAction } from '@kit.ArkUI';
import { router } from '@kit.ArkUI';
import { PreferencesUtil } from '@pura/harmony-utils';
import { UserInfo } from '../models/BillModel';
import { UserManager } from '../utils/UserManager';
import { imageFileImporter } from '../utils/ImageFileImporter';
import { dataService } from '../common/DataService';

@Entry
@Component
struct UserDetailView {
  @StorageLink('userInfo') userInfo: UserInfo | null = null;
  @State nickName: string = '';
  @State userId: string = '';
  @State avatarUrl:string = ''

  private userManager: UserManager = UserManager.getInstance();

  aboutToAppear() {
    // 从 Storage 获取用户信息
    const info = Storage.getUserInfo();
    if (info) {
      this.userId = info.userId || '';
      this.nickName = info.nickName || '账单鸭用户';
      this.avatarUrl = info.avatarUrl || 'app.media.user_de'
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 1. 顶部标题栏
        Row() {
          Image($r('app.media.Left_back'))
            .width(20)
          .onClick(() => {
            Storage.getNavigation().pop({
              result: { needRefresh: true }
            })
          })

          Text('个人信息').fontSize(20).fontWeight(700).margin({ left: 16 })
          Blank()

          // 保存按钮
          Text('完成')
            .fontSize(16)
            .fontWeight(600)
            .fontColor(ColorMain)
            .onClick(() => {
              this.saveUserInfo()
            })
        }
        .width('100%')
        .padding({ top: 40, bottom: 20, left: 20, right: 20 })

        Scroll() {
          Column({ space: 20 }) {
            // 2. 头像编辑区
            Column() {
              Stack({ alignContent: Alignment.BottomEnd }) {
                Stack() {
                  Circle({ width: 120, height: 120 })
                    .fill(Color.White)
                  Image(this.avatarUrl == 'app.media.user_de'?$r(this.avatarUrl): 'file://'+this.avatarUrl)
                    .width(120)
                    .height(120)
                    .clip(new Circle({ width: 120, height: 120 }))
                }
                Stack() {
                  Circle({ width: 30, height: 30 }).fill(ColorMain)
                  Text('📷').fontSize(14).fontColor(Color.White)
                }
                .offset({ x: 5, y: 5 })
                .shadow(ShadowCard)
              }
              .margin({ top: 30, bottom: 15 })

              Text('点击更换头像')
                .fontSize(13)
                .fontColor(ColorSubText)
            }
            .width('100%')
            .padding({ bottom: 20 })
            .onClick(() => {
              this.changeAvatar()
            })

            // 3. 修改表单区（只保留昵称）
            Column() {
              this.EditRow('昵称', this.nickName, (val: string) => {
                this.nickName = val
              })
            }
            .width('100%')
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)

            // 4. 安全与账户管理区
            Column() {
              this.CopyRow('User ID', this.userId)
              Divider().margin({ left: 16, right: 16 }).color(ColorBg)
              this.ActionRow('修改密码', '', () => {
                this.navigateToChangePassword()
              })
              Divider().margin({ left: 16, right: 16 }).color(ColorBg)
              this.ActionRow('切换账号', '', () => {
                this.showSwitchAccountConfirm()
              })
              Divider().margin({ left: 16, right: 16 }).color(ColorBg)
              this.ActionRow('退出登录', '', () => {
                this.showLogoutConfirm()
              }, true)
              Divider().margin({ left: 16, right: 16 }).color(ColorBg)
              this.ActionRow('注销账号', '', () => {
                this.showCancelAccountConfirm()
              }, true)
            }
            .width('100%')
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)

            // 5. 底部版权
            Column() {
              Text('Copyright © 2026 Account Duck.')
                .fontSize(11)
                .fontColor(ColorSubText)
                .opacity(0.6)
              Text('专注每一笔鸭鸭生活')
                .fontSize(11)
                .fontColor(ColorSubText)
                .opacity(0.6)
                .margin({ top: 4 })
            }
            .width('100%')
            .margin({ top: 40, bottom: 40 })
          }
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }

  // 保存用户信息
  private async saveUserInfo() {
    // 昵称不能为空校验
    if (!this.nickName || this.nickName.trim().length === 0) {
      promptAction.showToast({
        message: '昵称不能为空',
        duration: 2000
      });
      return;
    }

    try {
      const currentUser = Storage.getUserInfo();
      if (currentUser && currentUser.userId) {
        // 更新昵称
        const result = await this.userManager.updateUserInfo(currentUser.userId, {
          nickName: this.nickName
        });

        if (result.success && result.user) {
          // 直接修改当前用户对象
          currentUser.avatarUrl = this.avatarUrl
          currentUser.nickName = this.nickName;
          // 持久化到磁盘
          PreferencesUtil.putSync('UserInfo', currentUser);
          // 同步到内存
          Storage.saveUserInfo(currentUser);

          promptAction.showToast({
            message: '保存成功',
            duration: 2000
          });

          Storage.getNavigation().pop({
            result: { needRefresh: true }
          })
        } else {
          promptAction.showToast({
            message: result.message || '保存失败',
            duration: 2000
          });
        }
      }
    } catch (error) {
      console.error('保存用户信息失败：', error);
      promptAction.showToast({
        message: '保存失败，请稍后重试',
        duration: 2000
      });
    }
  }

  // 更换头像
  private async changeAvatar() {
    try {
      // 调用相册选择器导入图片
      // 参数 1 表示只选择一张头像
      const savedPaths = await imageFileImporter.importImages(1);

      if (savedPaths.length > 0) {
        // 获取保存后的沙箱路径
        const newAvatarPath = savedPaths[0];

        // 更新当前页面的头像状态
        this.avatarUrl = newAvatarPath;



        promptAction.showToast({
          message: '点击完成即可保存头像',
          duration: 2000
        });

        console.log('【头像更新】新路径:', newAvatarPath);
      }
    } catch (error) {
      console.error('【头像更新】失败:', error);
      promptAction.showToast({
        message: '头像设置失败，请重试',
        duration: 2000
      });
    }
  }

  // 切换账号确认弹窗
  private showSwitchAccountConfirm() {
    AlertDialog.show({
      title: '提示',
      message: '确定要切换账号吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      offset: { dx: 0, dy: -20 },
      primaryButton: {
        value: '取消',
        action: () => {
          console.info('取消切换账号');
        }
      },
      secondaryButton: {
        value: '确定',
        action: () => {
          this.switchAccount();
        }
      }
    });
  }

  // 切换账号
  private switchAccount() {
    // 清除用户登录状态
    PreferencesUtil.putSync('UserInfo', '');
    PreferencesUtil.putSync('isLogin', false);
    Storage.saveUserInfo({} as UserInfo);

    promptAction.showToast({
      message: '已退出，请重新登录',
      duration: 2000
    });

    Storage.getNavigation().pushPath({
      name: "LoginView",
      onPop: () => {
        this.loadUserInfo()
        Storage.getNavigation().pop({ result: { needRefresh: true } });
      }
    });
    // Storage.getNavigation().clear();
    // Storage.getNavigation().pushPath({
    //   name: "LoginView",
    //   param:[],
    //   onPop: () => {
    //
    //   }
    // })
  }

  // 加载用户信息
  private async loadUserInfo() {
    const userInfo = Storage.getUserInfo();
    console.log('用户信息', JSON.stringify(userInfo));

    if (userInfo && userInfo.userId) {
      this.userId = userInfo.userId || '';
      this.nickName = userInfo.nickName || '账单鸭用户';
      const avatar = userInfo.avatarUrl;
      this.avatarUrl = (avatar && avatar !== '') ? avatar : 'app.media.user_de';

      // 刷新全局账单数据
      await this.refreshBillsData(userInfo.userId);
    } else {
      this.nickName = '未登录';
      this.userId = '';
      this.avatarUrl = 'app.media.user_de';

      // 未登录时清空全局账单
      AppStorage.setOrCreate('globalBills', []);
    }
  }

  // 刷新账单数据
  private async refreshBillsData(userId: string) {
    try {
      // 重新获取账单数据
      const bills = await dataService.getBillsByUserId(userId);

      // 更新全局状态，账单列表页会自动刷新
      AppStorage.setOrCreate('globalBills', bills);

      console.log(`账单数据已刷新，共 ${bills.length} 条记录`);
    } catch (error) {
      console.error('刷新账单数据失败:', error);
    }
  }

  // 退出登录确认弹窗
  private showLogoutConfirm() {
    AlertDialog.show({
      title: '提示',
      message: '确定要退出登录吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      offset: { dx: 0, dy: -20 },
      primaryButton: {
        value: '取消',
        action: () => {
          console.info('取消退出登录');
        }
      },
      secondaryButton: {
        value: '确定',
        action: () => {
          this.logout();
        }
      }
    });
  }

  // 退出登录逻辑
  private logout() {
    // 清除用户登录状态
    PreferencesUtil.putSync('UserInfo', '');
    PreferencesUtil.putSync('isLogin', false);
    Storage.saveUserInfo({} as UserInfo);

    promptAction.showToast({
      message: '已退出登录',
      duration: 2000
    });

    Storage.getNavigation().pop({
      result: { needRefresh: true }
    })
  }

  // 注销账号确认弹窗
  private showCancelAccountConfirm() {
    AlertDialog.show({
      title: '⚠️ 危险操作',
      message: '注销账号后将永久删除所有数据，不可恢复。确定要注销吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      offset: { dx: 0, dy: -20 },
      primaryButton: {
        value: '我再想想',
        action: () => {
          console.info('取消注销账号');
        }
      },
      secondaryButton: {
        value: '确认注销',
        action: () => {
          this.cancelAccount();
        }
      }
    });
  }

  // 注销账号逻辑：彻底清理云端与本地数据
  private async cancelAccount() {
    try {
      const currentUser = Storage.getUserInfo();
      if (currentUser?.userId) {
        const uid = currentUser.userId;

        // 1. 清理本地数据库中的所有账单
        const userInfo = Storage.getUserInfo();
        if (userInfo?.userId) {
          try {
            await dataService.deleteAllBills(userInfo.userId);
            PreferencesUtil.putSync('lastSyncTime', '');
            promptAction.showToast({ message: '已清除所有本地数据' });
          } catch (e) {
            promptAction.showToast({ message: '操作失败' });
          }
        }

        // 2. 调用 UserManager 删除云端用户信息
        // 注意：UserManager.deleteUser 内部执行了 this.db.deleteOne('UserInfo', ...)
        const result = await this.userManager.deleteUser(uid);

        if (result.success) {
          promptAction.showToast({
            message: '账号及数据已永久注销',
            duration: 2000
          });

          // 3. 清除所有登录状态和缓存
          PreferencesUtil.putSync('UserInfo', '');
          PreferencesUtil.putSync('isLogin', false);
          Storage.saveUserInfo({} as UserInfo);

          // 4. 返回并通知上层刷新（通常会跳转到登录页）
          Storage.getNavigation().pop({
            result: { needRefresh: true }
          })
        } else {
          promptAction.showToast({
            message: result.message || '注销失败',
            duration: 2000
          });
        }
      }
    } catch (error) {
      console.error('注销流程异常：', error);
      promptAction.showToast({
        message: '注销失败，请稍后重试',
        duration: 2000
      });
    }
  }

  // 跳转到修改密码页面
  private navigateToChangePassword() {
    Storage.getNavigation().pushPath({
      name: 'ChangePasswordView',
      param: '',
      onPop: () => {
        console.info('返回个人信息页面');

        // 重新检查用户信息
        const userInfo = Storage.getUserInfo();
        const isLogin = PreferencesUtil.getSync('isLogin', false);

        if (!isLogin || !userInfo || !userInfo.userId) {
          // 没有用户信息，跳转到登录页
          Storage.getNavigation().pushPathByName('LoginView',[])
          return;
        }

        // 有用户信息，刷新页面数据
        this.userId = userInfo.userId || '';
        this.nickName = userInfo.nickName || '账单鸭用户';

        // 可选：刷新StorageLink
        this.userInfo = userInfo;
      }
    });
  }

  // 编辑行
  @Builder EditRow(label: string, value: string, onChange: (val: string) => void) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(ColorText)
        .width(80)

      TextInput({ text: value })
        .fontSize(15)
        .fontColor(ColorMain)
        .backgroundColor(Color.Transparent)
        .textAlign(TextAlign.End)
        .layoutWeight(1)
        .onChange(onChange)
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
  }

  // 操作行
  @Builder ActionRow(label: string, icon: string, onClick: () => void, isDanger: boolean = false) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(isDanger ? '#FF3B30' : ColorText)
      Blank()
      Row({ space: 8 }) {
        if (icon) {
          Text(icon)
            .fontSize(14)
            .fontColor(isDanger ? '#FF3B30' : ColorSubText)
        }
        Text('❯')
          .fontSize(14)
          .fontColor(isDanger ? '#FF3B30' : '#D1D1D1')
      }
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
    .onClick(onClick)
  }

  // 复制行
  @Builder CopyRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(ColorText)
      Blank()
      Row({ space: 8 }) {
        Text(value)
          .fontSize(14)
          .fontColor(ColorSubText)
        Text('复制')
          .fontSize(14)
          .fontColor(ColorMain)
      }
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      this.copyToClipboard(value)
    })
  }

  // 复制到剪贴板
  private copyToClipboard(text: string) {
    try {
      promptAction.showToast({
        message: `已复制 ${text}`,
        duration: 2000
      })
      console.info('Copied:', text)
    } catch (error) {
      promptAction.showToast({
        message: '复制失败',
        duration: 2000
      })
    }
  }
}

@Builder
export function UserDetailViewBuilder() {
  UserDetailView()
}