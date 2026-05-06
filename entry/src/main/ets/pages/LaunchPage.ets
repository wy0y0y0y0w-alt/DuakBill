import { promptAction, router } from '@kit.ArkUI'
import { preferences } from '@kit.ArkData'
import { GlobalContext } from '@pura/harmony-utils'
import { common } from '@kit.AbilityKit'
import { startAppGalleryDetailAbility } from '../utils/UniversalUtil'

@Entry
@Component
struct LaunchPage {
  @State appName: string = '语音备忘录音机'
  @State private countdown: number = 3
  @State private isDialogOpen: boolean = false
  @State private showRateDialog: boolean = false
  @State private loginCountDisplay: number = 0
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext
  private timerId: number = -1
  private hasCheckedPrivacy: boolean = false
  private isAgreed: boolean = false
  private loginCount: number = 0
  private prefsCache: preferences.Preferences | null = null

  // 隐私协议弹窗控制器
  dialogControllerRename: CustomDialogController = new CustomDialogController({
    builder: CustomRenameDialog({
      cancel: () => { this.onCancel() },
      confirm: () => { this.onConfirm() },
      showAgreement: (type: string) => { this.showAgreement(type) }
    }),
    autoCancel: false,
    maskColor: 'rgba(0, 0, 0, 0.7)'
  })

  // 评价弹窗控制器
  rateDialogController: CustomDialogController = new CustomDialogController({
    builder: RateDialog({
      onLater: () => { this.onRateLater() },
      onRate: () => { this.onRateNow() },
      onFeedback: () => { }
    }),
    autoCancel: false,
    maskColor: 'rgba(0, 0, 0, 0.7)'
  })

  aboutToAppear(): void {
    console.log('🚀 [LaunchPage] aboutToAppear 启动')
    this.initPrivacyCheck()
  }

  onPageShow(): void {
    console.log('📱 [LaunchPage] onPageShow, 当前登录次数:', this.loginCount)
    const fromAgreementPage = GlobalContext.getContext().getObject('fromAgreementPage') as boolean
    console.log('fromAgreementPage:', fromAgreementPage)

    if (fromAgreementPage) {
      GlobalContext.getContext().setObject('fromAgreementPage', false)
      console.log('从协议页面返回，检查是否需要重新显示弹窗')
      console.log('isAgreed:', this.isAgreed, 'isDialogOpen:', this.isDialogOpen)

      if (!this.isAgreed && !this.isDialogOpen) {
        console.log('重新显示隐私协议弹窗')
        setTimeout(() => {
          this.openPrivacyDialog()
        }, 100)
      }
    }
  }

  aboutToDisappear(): void {
    this.clearTimer()
  }

  // 获取偏好存储实例（带缓存）
  async getDataPreferences(): Promise<preferences.Preferences> {
    if (this.prefsCache) {
      return this.prefsCache
    }
    this.prefsCache = await preferences.getPreferences(this.context, 'soundToTextStore')
    return this.prefsCache
  }

  // ✅ 修复：增加登录次数并返回最新值
  async incrementLoginCount(): Promise<number> {
    try {
      const prefs = await this.getDataPreferences()
      // 1. 直接从数据库读取最新值，避免使用可能未同步的类成员变量
      const currentVal = await prefs.get('loginCount', 0)
      let count = typeof currentVal === 'number' ? currentVal : 0

      // 2. 增加次数
      count++

      // 3. 写入并强制刷新到磁盘 (flush 非常重要)
      await prefs.put('loginCount', count)
      await prefs.flush()

      // 4. 同步更新 UI 状态
      this.loginCount = count
      this.loginCountDisplay = count

      console.log('✅ [incrementLoginCount] 成功更新次数至:', count)
      return count
    } catch (error) {
      console.error('❌ [incrementLoginCount] 失败:', error.message)
      return this.loginCount
    }
  }

  // ✅ 修复：初始化隐私检查逻辑
  async initPrivacyCheck() {
    if (this.hasCheckedPrivacy) return

    try {
      const prefs = await this.getDataPreferences()
      const isAgreed = await prefs.get('isPrivacyAgreed', false)
      this.isAgreed = !!isAgreed

      console.log('📋 [initPrivacyCheck] 隐私协议状态:', this.isAgreed)

      if (this.isAgreed) {
        this.hasCheckedPrivacy = true
        // 关键修复：等待次数增加完成后，再检查评价弹窗
        const finalCount = await this.incrementLoginCount()
        this.startCountdown()

        // 传入最新的 count 进行判断
        await this.checkAndShowRateDialog(finalCount)
      } else {
        console.log('📋 [initPrivacyCheck] 用户未同意协议，显示弹窗')
        this.hasCheckedPrivacy = true
        setTimeout(() => {
          this.openPrivacyDialog()
        }, 500)
      }
    } catch (error) {
      console.error('检查隐私状态失败:', error.message)
      this.hasCheckedPrivacy = true
      setTimeout(() => {
        this.openPrivacyDialog()
      }, 500)
    }
  }

  // ✅ 修复：修改评价弹窗判断逻辑
  async checkAndShowRateDialog(currentCount: number) {
    // 第7次登录时显示评价弹窗（可根据需要修改次数）
    if (currentCount === 7) {
      const shouldShow = await this.shouldShowRateDialog()
      if (shouldShow) {
        console.log('⭐ [checkAndShowRateDialog] 第7次登录，显示评价弹窗')
        setTimeout(() => {
          this.rateDialogController.open()
        }, 500)
      }
    } else {
      console.log('⭐ [checkAndShowRateDialog] 当前次数:', currentCount, '不满足显示条件')
    }
  }

  // 立即评价
  onRateNow() {
    console.log('用户点击立即评价')
    startAppGalleryDetailAbility(getContext() as common.UIAbilityContext, '语音备忘录音机')
    this.saveNeverAsk()
  }

  // 稍后评价
  onRateLater() {
    console.log('用户点击稍后评价')
    this.closeRateDialog()
  }

  // 不再提示
  async onNeverAsk() {
    console.log('用户点击不再提示')
    await this.saveNeverAsk()
    this.closeRateDialog()
  }

  // 保存不再提示标记
  async saveNeverAsk() {
    try {
      const prefs = await this.getDataPreferences()
      await prefs.put('neverAskRate', true)
      await prefs.flush()
      console.log('已设置不再提示评价')
    } catch (error) {
      console.error('保存不再提示标记失败:', error.message)
    }
  }

  // 检查是否已经选择不再提示
  async shouldShowRateDialog(): Promise<boolean> {
    try {
      const prefs = await this.getDataPreferences()
      const neverAsk = await prefs.get('neverAskRate', false)
      return neverAsk !== true
    } catch (error) {
      return true
    }
  }

  // 打开弹窗并更新状态
  private openPrivacyDialog() {
    this.isDialogOpen = true
    this.dialogControllerRename.open()
  }

  // 关闭弹窗并更新状态
  private closePrivacyDialog() {
    this.isDialogOpen = false
    this.dialogControllerRename.close()
  }

  // 关闭评价弹窗
  private closeRateDialog() {
    this.rateDialogController.close()
  }

  // 不同意隐私协议 - 退出应用
  onCancel() {
    this.isDialogOpen = false
    promptAction.showDialog({
      title: '提示',
      message: '不同意隐私协议将无法使用本应用',
      buttons: [
        {
          text: '再想想',
          color: '#ff0c0c0c'
        },
        {
          text: '确认退出',
          color: '#FF3B30'
        }
      ]
    }).then(result => {
      if (result.index === 1) {
        this.context.terminateSelf().catch((err: Error) => {
          console.error('应用退出失败:', err.message)
        })
      } else {
        this.dialogControllerRename.open()
      }
    })
  }

  // ✅ 修复：同意隐私协议 - 保存状态并跳转
  async onConfirm() {
    this.isAgreed = true
    this.isDialogOpen = false
    await this.saveAgreePrivacy()
    // 增加等待，确保次数更新完成
    const finalCount = await this.incrementLoginCount()
    this.startCountdown()
    await this.checkAndShowRateDialog(finalCount)
  }

  // 显示用户协议或隐私政策
  showAgreement(type: string) {
    console.log('查看协议:', type)

    GlobalContext.getContext().setObject('fromAgreementPage', true)

    let url = ''
    if (type === 'user') {
      url = 'pages/UserAgreementView'
    } else if (type === 'privacy') {
      url = 'pages/PrivacyPolicyView'
    }

    console.log('跳转到:', url)

    this.closePrivacyDialog()

    setTimeout(() => {
      router.pushUrl({ url })
        .then(() => {
          console.log('跳转协议页面成功')
        })
        .catch((err: Error) => {
          console.error('跳转协议页面失败:', err.message)
          setTimeout(() => {
            if (!this.isAgreed) {
              this.openPrivacyDialog()
            }
          }, 100)
        })
    }, 300)
  }

  // 保存用户同意隐私协议状态
  async saveAgreePrivacy() {
    try {
      const result = await this.getDataPreferences()
      await result.put('isPrivacyAgreed', true)
      await result.flush()
      console.log('隐私协议同意状态保存成功')
    } catch (error) {
      console.error('保存同意状态失败:', error.message)
    }
  }

  // 清理定时器
  clearTimer() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  // 开始倒计时
  startCountdown() {
    this.clearTimer()

    this.countdown = 3
    this.timerId = setInterval(() => {
      if (this.countdown > 1) {
        this.countdown--
        console.log('⏰ 倒计时:', this.countdown)
      } else {
        this.clearTimer()
        this.navigateToMain()
      }
    }, 1000)
  }

  // 跳转到首页
  navigateToMain() {
    console.log('🚀 跳转到首页，当前登录次数:', this.loginCount)
    router.replaceUrl({
      url: 'pages/Index'
    }).catch((err: Error) => {
      console.error('跳转首页失败:', err.message)
    })
  }

  build() {
    Stack() {
      // 背景图片
      Column()
        .width('100%')
        .height('100%')
        .backgroundImage($r('app.media.qidong'))
        .backgroundImageSize(ImageSize.Cover)

      // 调试信息层（开发完成后可以删除）
      // Column() {
      //   Text(`启动次数: ${this.loginCountDisplay}`)
      //     .fontSize(16)
      //     .fontColor(Color.White)
      //     .backgroundColor('rgba(0,0,0,0.6)')
      //     .padding(8)
      //     .borderRadius(8)
      //
      //   Text(`倒计时: ${this.countdown}s`)
      //     .fontSize(14)
      //     .fontColor(Color.White)
      //     .backgroundColor('rgba(0,0,0,0.6)')
      //     .padding(8)
      //     .borderRadius(8)
      //     .margin({ top: 10 })
      // }
      // .position({ x: 20, y: 100 })
      // .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}

// 隐私协议弹窗组件
@CustomDialog
struct CustomRenameDialog {
  controller?: CustomDialogController
  cancel: () => void = () => { }
  confirm: () => void = () => { }
  showAgreement: (type: string) => void = () => { }
  @State isChecked: boolean = false

  build() {
    Column({ space: 16 }) {
      Text('用户隐私协议')
        .font({ size: 18, weight: FontWeight.Bold })
        .fontColor(Color.Black)

      Scroll() {
        Text(
          '本应用尊重并保护所有用户的个人隐私信息。本应用为一款个人记账工具，主要用于记录用户日常收支数据及进行数据统计分析。\n\n' +

            '一、信息收集说明\n' +
            '本应用不会在后台或静默状态下收集您的设备敏感信息，也不会获取您的设备唯一标识（如IMEI、IMSI等）。\n' +
            '在使用过程中，您主动输入的信息（如账单数据、分类信息等）仅用于本地数据存储与展示。\n\n' +

            '二、数据存储与使用\n' +
            '1. 本地存储：用户账单数据默认存储在本地设备中，用于实现离线记账功能；\n' +
            '2. 云端备份：当用户主动选择数据备份功能时，数据将上传至云端（CloudDB）进行存储，用于数据备份与恢复；\n' +
            '3. 用户信息：用户登录信息仅用于身份识别与数据隔离，不会用于其他用途。\n\n' +

            '三、权限使用说明\n' +
            '1. 存储权限：用于读取或保存数据文件（如数据导入导出）；\n' +
            '2. 网络权限：用于用户登录及数据备份与恢复功能。\n\n' +

            '四、信息安全\n' +
            '本应用不会向任何第三方出售或提供您的个人数据。所有数据仅用于本应用功能实现。\n\n' +

            '五、用户权利\n' +
            '用户可以随时删除本地数据或通过应用功能管理个人数据。\n\n' +

            '六、政策更新\n' +
            '本隐私政策可能根据产品功能更新进行调整，更新后将在应用中展示。\n\n' +

            '感谢您使用本应用！'
        )
          .fontSize(12)
          .lineHeight(20)
      }
      .height(220)
      .width('100%')

      this.xieyi()

      Row({ space: 40 }) {
        Button('不同意')
          .width(120)
          .height(44)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .fontColor('#333333')
          .borderRadius(8)
          .onClick(() => {
            this.cancel()
            this.controller?.close()
          })

        Button('同意')
          .width(120)
          .height(44)
          .fontSize(16)
          .backgroundColor('#007AFF')
          .fontColor(Color.White)
          .borderRadius(8)
          .onClick(() => {
            if (this.isChecked) {
              this.confirm()
              this.controller?.close()
            } else {
              promptAction.showToast({ message: '请先勾选同意' })
            }
          })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  xieyi() {
    Row() {
      Checkbox()
        .select(this.isChecked)
        .onChange((value: boolean) => {
          this.isChecked = value
        })
        .width(20)
        .height(20)
        .margin({ right: 8 })

      Text('我已阅读并同意')
        .fontSize(12)
        .fontColor('#333333')

      Text('《用户协议》')
        .fontSize(12)
        .fontColor('#ffff0000')
        .onClick(() => {
          this.showAgreement('user')
        })

      Text('《隐私政策》')
        .fontSize(12)
        .fontColor('#ffff0000')
        .onClick(() => {
          this.showAgreement('privacy')
        })
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .alignItems(VerticalAlign.Center)
  }
}

// 评价弹窗组件
@CustomDialog
struct RateDialog {
  controller?: CustomDialogController
  onLater: () => void = () => { }
  onRate: () => void = () => { }
  onFeedback: () => void = () => { }

  build() {
    Column({ space: 20 }) {
      Text('使用体验如何？')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Text('如果您觉得本应用对您有帮助，欢迎进行评价或提出宝贵建议。')
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .margin({ left: 20, right: 20 })

      Row({ space: 12 }) {
        Button('暂不评价')
          .width(100)
          .height(40)
          .fontSize(14)
          .backgroundColor('#F5F5F5')
          .fontColor('#666666')
          .borderRadius(20)
          .onClick(() => {
            this.onLater()
            this.controller?.close()
          })

        Button('去评价')
          .width(100)
          .height(40)
          .fontSize(14)
          .backgroundColor('#FF9500')
          .fontColor(Color.White)
          .borderRadius(20)
          .onClick(() => {
            this.onRate()
            this.controller?.close()
          })
      }
      .margin({ top: 8 })
    }
    .width('85%')
    .padding(20)
    .borderRadius(24)
  }
}