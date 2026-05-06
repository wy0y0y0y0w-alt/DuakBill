import {
  ColorMain, ColorMainLight, ColorMainBg, ColorBg, ColorCard,
  ColorText, ColorSubText, RadiusBig, RadiusSmall, RadiusButton,
  ShadowCard, GradientMain, ClickScale
} from '../common/CommonStyle';
import { UserManager } from '../utils/UserManager';
import { PreferencesUtil } from '@pura/harmony-utils';
import { promptAction } from '@kit.ArkUI';
import { UserInfo } from '../models/BillModel';
import { Storage } from '../common/StorageManager';
import router from '@ohos.router';

// --- 定义参数接口 ---

interface InputOptions {
  icon: string;
  hint: string;
  bindVal: string;
  type: InputType;
  onChange: (value: string) => void;
}

interface TabOptions {
  label: string;
  active: boolean;
  onTap: () => void;
}

@Component
struct LoginView {
  // --- 状态变量 ---
  @State phoneNumber: string = ''
  @State password: string = ''
  @State nickName: string = ''
  @State isLoading: boolean = false
  @State isLoginMode: boolean = true // 控制 登录/注册 切换
  @State isResetMode: boolean = false // 控制 重置密码 模式

  // ✅ 新增：协议勾选
  @State agreeProtocol: boolean = false

  private userManager: UserManager = UserManager.getInstance()

  aboutToAppear(): void {
    const userInfo = Storage.getUserInfo();
    if (userInfo && userInfo.userId) {
      this.navigateToHome();
    }
  }

  aboutToDisappear(): void {
    const userInfo = Storage.getUserInfo();
    if (userInfo && userInfo.userId) {
      this.navigateToHome();
    }
  }

  private showMessage(message: string) {
    promptAction.showToast({ message: message, duration: 2000 });
  }

  private saveUserInfo(phoneNumber: string, serverData: UserInfo) {
    const newUserInfo: UserInfo = {
      userId: serverData.userId,
      phoneNumber: phoneNumber,
      avatarUrl: serverData.avatarUrl ?? '',
      nickName: serverData.nickName ?? (this.nickName.trim() || '小鸭同学'),
      userstatus: serverData.userstatus ?? 1,
      authUid: serverData.authUid ?? 'app.media.user_de',
      registerTime: serverData.registerTime ?? new Date()
    };
    PreferencesUtil.putSync('UserInfo', newUserInfo);
    PreferencesUtil.putSync('isLogin', true);
    Storage.saveUserInfo(newUserInfo);
  }

  private navigateToHome() {
    const pathStack = Storage.getNavigation();
    if (pathStack) {
      pathStack.pop({ result: { needRefresh: true } }, true);
    }
    // router.replaceUrl({url:'pages/Index'})
  }

  // --- 核心业务逻辑 ---

  async handleSubmit() {
    if (this.isResetMode) {
      await this.handleResetPassword();
    } else {
      this.isLoginMode ? await this.handleLogin() : await this.handleRegister();
    }
  }

  async handleLogin() {
    if (!this.phoneNumber || !this.password) {
      this.showMessage('请填写手机号和密码');
      return;
    }
    this.isLoading = true;
    try {
      const result = await this.userManager.login(this.phoneNumber, this.password);
      if (result.success && result.user) {
        this.saveUserInfo(this.phoneNumber, result.user as UserInfo);
        this.navigateToHome();
      } else {
        this.showMessage(result.message || '登录失败');
      }
    } finally {
      this.isLoading = false;
    }
  }

  async handleRegister() {
    if (this.phoneNumber.length < 11 || this.password.length < 6) {
      this.showMessage('手机号或密码格式不符');
      return;
    }
    this.isLoading = true;
    try {
      const result = await this.userManager.register(this.phoneNumber, this.password, this.nickName);
      if (result.success) {
        this.showMessage('注册成功！已为你自动切换至登录');
        this.isLoginMode = true; // 自动切换模式
        this.password = ''; // 清空密码状态
      } else {
        this.showMessage(result.message || '注册失败');
      }
    } finally {
      this.isLoading = false;
    }
  }

  async handleResetPassword() {
    this.isLoading = true;
    try {
      const result = await this.userManager.resetPassword(this.phoneNumber, this.password);
      if (result.success) {
        this.showMessage('重置成功');
        this.isResetMode = false;
        this.isLoginMode = true;
        this.password = '';
      } else {
        this.showMessage(result.message || '重置失败');
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 1. Header Section
        Column() {
          Image($r('app.media.NewLoge_qian'))
            .width(100)
            .margin({ bottom: 10 })
          Text(this.isResetMode ? '找回密码' : (this.isLoginMode ? '欢迎回来' : '新朋友注册'))
            .fontSize(26).fontWeight(FontWeight.Bold).fontColor(ColorText)
          Text('鸭鸭记账 · 治愈你的每一笔账单')
            .fontSize(14).fontColor(ColorSubText).margin({ top: 8 })
        }
        .margin({ top: 80, bottom: 40 })

        // 2. Form Card
        Column() {
          if (!this.isResetMode) {
            Row() {
              this.TabItem({
                label: '登录',
                active: this.isLoginMode,
                onTap: () => {
                  this.isLoginMode = true;
                  this.password = '';
                }
              })
              this.TabItem({
                label: '注册',
                active: !this.isLoginMode,
                onTap: () => {
                  this.isLoginMode = false;
                  this.password = '';
                }
              })
            }
            .width('100%')
            .height(44)
            .backgroundColor(ColorBg)
            .borderRadius(RadiusSmall)
            .padding(2)
            .margin({ bottom: 25 })
          }

          Column({ space: 14 }) {
            this.CustomInput({
              icon: '📱',
              hint: '手机号',
              bindVal: this.phoneNumber,
              type: InputType.PhoneNumber,
              onChange: (val) => { this.phoneNumber = val }
            })

            if (this.isResetMode) {
              this.CustomInput({
                icon: '🔑',
                hint: '设置新密码',
                bindVal: this.password,
                type: InputType.Password,
                onChange: (val) => { this.password = val }
              })
            } else {
              this.CustomInput({
                icon: '🔒',
                hint: '密码',
                bindVal: this.password,
                type: InputType.Password,
                onChange: (val) => { this.password = val }
              })
              if (!this.isLoginMode) {
                this.CustomInput({
                  icon: '👤',
                  hint: '昵称 (选填)',
                  bindVal: this.nickName,
                  type: InputType.Normal,
                  onChange: (val) => { this.nickName = val }
                })
              }
            }

            // ✅ 新增：协议
            Row() {
              Checkbox()
                .select(this.agreeProtocol)
                .onChange((val: boolean) => {
                  this.agreeProtocol = val
                })
                .width(16)
                .height(16)
                .margin({ right: 6 })

              Text('我已阅读并同意')
                .fontSize(12)
                .fontColor(ColorSubText)

              Text('《用户协议》')
                .fontSize(12)
                .fontColor(ColorMain)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/UserAgreementView' })
                })

              Text(' 和 ')
                .fontSize(12)

              Text('《隐私政策》')
                .fontSize(12)
                .fontColor(ColorMain)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/PrivacyPolicyView' })
                })
            }
            .margin({ top: 10 })
            .alignItems(VerticalAlign.Center)

            // 主按钮
            Button() {
              if (this.isLoading) {
                LoadingProgress().width(24).height(24).color(Color.White)
              } else {
                Text(this.isResetMode ? '确认重置' : (this.isLoginMode ? '立即登录' : '注册账号'))
                  .fontColor(Color.White).fontWeight(FontWeight.Bold)
              }
            }
            .width('100%')
            .height(54)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [[GradientMain[0], 0.0], [GradientMain[1], 1.0]]
            })
            .borderRadius(RadiusButton)
            .margin({ top: 15 })
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: ClickScale.x })
            .onClick(() => {
              if (!this.agreeProtocol) {
                this.showMessage('请先阅读并同意相关协议')
                return
              }
              this.handleSubmit()
            })
          }
        }
        .width('90%')
        .padding(24)
        .backgroundColor(ColorCard)
        .borderRadius(RadiusBig)
        .shadow({ radius: ShadowCard.radius, color: ShadowCard.color, offsetY: ShadowCard.offsetY })
      }
      .width('100%').height('100%').backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }

  @Builder
  TabItem(opts: TabOptions) {
    Text(opts.label)
      .layoutWeight(1)
      .height('100%')
      .textAlign(TextAlign.Center)
      .fontSize(14)
      .fontWeight(opts.active ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(opts.active ? ColorText : ColorSubText)
      .backgroundColor(opts.active ? ColorCard : Color.Transparent)
      .borderRadius(RadiusSmall - 2)
      .shadow(opts.active ? { radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 } : undefined)
      .onClick(opts.onTap)
  }

  @Builder
  CustomInput(opts: InputOptions) {
    Row() {
      TextInput({ placeholder: opts.hint, text: opts.bindVal })
        .type(opts.type)
        .layoutWeight(1)
        .fontSize(15)
        .placeholderColor(ColorSubText)
        .backgroundColor(Color.Transparent)
        .caretColor(ColorMain)
        .onChange((value: string) => {
          opts.onChange(value);
        })
    }
    .width('100%')
    .height(56)
    .backgroundColor(ColorBg)
    .borderRadius(RadiusSmall)
  }
}

@Builder
export function LoginViewBuilder() {
  LoginView()
}