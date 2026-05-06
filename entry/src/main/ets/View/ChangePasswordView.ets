// ChangePasswordView.ets
import {
  ColorMain, ColorBg, ColorText, ColorSubText,
  RadiusBig, ColorCard, ColorMainBg, ShadowCard, RadiusButton, RadiusSmall
} from '../common/CommonStyle';
import { promptAction } from '@kit.ArkUI';
import { Storage } from '../common/StorageManager';
import { UserManager } from '../utils/UserManager';
import { UserInfo } from '../models/BillModel';
import { PreferencesUtil } from '@pura/harmony-utils';

@Entry
@Component
struct ChangePasswordView {
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  @State oldPasswordVisible: boolean = false;
  @State newPasswordVisible: boolean = false;
  @State confirmPasswordVisible: boolean = false;

  private userManager: UserManager = UserManager.getInstance();

  // 保存密码
  private async savePassword(): Promise<void> {
    if (!this.oldPassword || this.oldPassword.trim().length === 0) {
      promptAction.showToast({ message: '请输入旧密码' });
      return;
    }

    if (!this.newPassword || this.newPassword.length < 6) {
      promptAction.showToast({ message: '新密码长度不能少于6位' });
      return;
    }

    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: '两次输入的新密码不一致' });
      return;
    }

    this.isLoading = true;

    try {
      const userInfo = Storage.getUserInfo();
      if (!userInfo || !userInfo.phoneNumber) {
        promptAction.showToast({ message: '用户信息获取失败' });
        return;
      }

      const result = await this.userManager.changePassword(
        userInfo.phoneNumber,
        this.oldPassword,
        this.newPassword
      );

      if (result.success) {
        promptAction.showToast({ message: '密码修改成功，请重新登录' });
        PreferencesUtil.putSync('UserInfo', '');
        PreferencesUtil.putSync('isLogin', false);
        Storage.saveUserInfo({} as UserInfo);
        Storage.getNavigation().pop({ result: { needRefresh: true } });
      } else {
        promptAction.showToast({ message: result.message || '修改失败' });
      }
    } catch (error) {
      console.error('修改密码失败:', error);
      promptAction.showToast({ message: '修改失败，请稍后重试' });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部标题栏
        Row() {
          Image($r('app.media.Left_back'))
            .width(24)
            .height(24)
            .onClick(() => {
              Storage.getNavigation().pop();
            })

          Text('修改密码')
            .fontSize(20)
            .fontWeight(700)
            .margin({ left: 12 })
            .fontColor(ColorText)

          Blank()

          if (!this.isLoading) {
            Text('保存')
              .fontSize(16)
              .fontWeight(600)
              .fontColor(ColorMain)
              .onClick(() => {
                this.savePassword();
              })
          } else {
            LoadingProgress()
              .width(24)
              .height(24)
              .color(ColorMain)
          }
        }
        .width('100%')
        .padding({ top: 40, bottom: 20, left: 20, right: 20 })
        .backgroundColor(ColorBg)


          Column({ space: 20 }) {
            // 密码修改卡片
            Column({ space: 0 }) {
              // 旧密码
              this.PasswordInputRow(
                '旧密码',
                this.oldPassword,
                (val: string) => { this.oldPassword = val },
                this.oldPasswordVisible,
                (val: boolean) => { this.oldPasswordVisible = val }
              )

              Divider().margin({ left: 16, right: 16 }).color(ColorBg).opacity(0.6)

              // 新密码
              this.PasswordInputRow(
                '新密码',
                this.newPassword,
                (val: string) => { this.newPassword = val },
                this.newPasswordVisible,
                (val: boolean) => { this.newPasswordVisible = val }
              )

              Divider().margin({ left: 16, right: 16 }).color(ColorBg).opacity(0.6)

              // 确认新密码
              this.PasswordInputRow(
                '确认密码',
                this.confirmPassword,
                (val: string) => { this.confirmPassword = val },
                this.confirmPasswordVisible,
                (val: boolean) => { this.confirmPasswordVisible = val }
              )
            }
            .width('100%')
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)

            // 提示信息卡片
            Column({ space: 12 }) {
              Row({ space: 8 }) {
                Text('🔒')
                  .fontSize(16)
                Text('密码安全规则')
                  .fontSize(14)
                  .fontWeight(600)
                  .fontColor(ColorText)
              }
              .width('100%')
              .margin({ bottom: 4 })

              Column({ space: 8 }) {
                this.RuleItem('•', '密码长度至少6位')
                this.RuleItem('•', '建议使用字母+数字组合')
                this.RuleItem('•', '修改成功后需要重新登录')
              }
              .width('100%')
              .margin({ left: 8 })
            }
            .width('100%')
            .padding(16)
            .backgroundColor(ColorCard)
            .borderRadius(RadiusBig)
            .shadow(ShadowCard)
            .alignItems(HorizontalAlign.Start)
          }
          .padding({ left: 16, right: 16, top: 20, bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }

  // 密码输入行
  @Builder
  PasswordInputRow(
    label: string,
    value: string,
    onChange: (val: string) => void,
    isVisible: boolean,
    onVisibleChange: (val: boolean) => void
  ) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(ColorText)
        .width(70)

      TextInput({ placeholder: `请输入${label}`, text: value })
        .type(isVisible ? InputType.Normal : InputType.Password)
        .fontSize(15)
        .fontColor(ColorText)
        .backgroundColor(Color.Transparent)
        .layoutWeight(1)
        .placeholderColor(ColorSubText)
        .onChange(onChange)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
  }

  // 规则项
  @Builder
  RuleItem(dot: string, text: string) {
    Row({ space: 8 }) {
      Text(dot)
        .fontSize(13)
        .fontColor(ColorMain)
      Text(text)
        .fontSize(12)
        .fontColor(ColorSubText)
    }
    .width('100%')
  }
}

@Builder
export function ChangePasswordViewBuilder() {
  ChangePasswordView()
}