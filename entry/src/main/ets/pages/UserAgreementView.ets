import { router } from "@kit.ArkUI"

@Builder
export function UserAgreementBuilder(name: string) {
  UserAgreementView()
}

@Entry
@Component
export struct UserAgreementView {
  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.Left_back'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back()
          })
        Text('用户协议')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        Text(' ')
          .width(24)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 40, bottom: 12 })
      .backgroundColor(Color.White)
      .justifyContent(FlexAlign.SpaceBetween)

      // 可滚动的内容区域
      Scroll() {
        Column({ space: 16 }) {
          this.AgreementHeader()
          this.Section1()
          this.Section2()
          this.Section3()
          this.Section4()
          this.Section5()
          this.Section6()
          this.Section7()
          this.Section8()
          this.Section9()
          this.AgreementFooter()
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 32 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  // 头部标题和引言
  @Builder
  AgreementHeader() {
    Column() {
      Text('用户协议')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 8 })

      Text('更新与发布日期：2026年5月3日')
        .fontSize(13)
        .fontColor('#999999')
        .width('100%')
        .margin({ bottom: 4 })

      Text('生效日期：2026年5月6日')
        .fontSize(13)
        .fontColor('#999999')
        .width('100%')
        .margin({ bottom: 16 })

      Text('欢迎您使用鸭梨记账软件与相关服务！')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 12 })
        .textAlign(TextAlign.Start)

      Text('请您务必认真阅读、充分理解本协议各条款内容，特别是免除或者限制责任的条款、法律适用和争议解决条款。如您未满18周岁，请在法定监护人的陪同下阅读本协议。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 16 })
        .textAlign(TextAlign.Start)
    }
    .width('100%')
  }

  // 1. 服务条款的确认和接纳
  @Builder
  Section1() {
    Column() {
      Text('1. 服务条款的确认和接纳')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('鸭梨记账（以下简称"本软件"）的所有权和运作权归鸭梨记账团队所有。用户通过完成注册程序并点击"同意"按钮，表示用户与鸭梨记账达成协议并接受本协议的全部条款。用户在使用本软件提供的各项服务之前，应仔细阅读本协议，如用户不同意本协议及/或随时对其的修改，请停止使用本软件提供的服务。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 2. 服务内容
  @Builder
  Section2() {
    Column() {
      Text('2. 服务内容')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('2.1 本软件提供记账、预算管理、数据统计、账单分析等核心功能，具体服务内容以本软件实际提供的为准。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('2.2 本软件有权根据实际情况调整、增减、优化服务内容，并会通过应用内公告等方式通知用户。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('2.3 本软件的部分服务可能需要网络支持，用户需自行承担网络接入产生的费用。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 3. 用户账号
  @Builder
  Section3() {
    Column() {
      Text('3. 用户账号')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('3.1 用户在使用本软件前需要注册一个账号，账号应当使用手机号码或电子邮箱绑定。用户应保证提供的注册资料真实、准确、完整、合法有效。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('3.2 用户有义务妥善保管账号及密码，并对以其账号进行的所有活动和事件负法律责任。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('3.3 如用户发现账号遭到未授权使用或发生其他安全问题时，应立即通知本软件。因用户保管不当导致的损失，本软件不承担责任。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('3.4 用户可以选择注销账号，注销后所有数据将被永久删除，且无法恢复。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 4. 用户个人信息保护
  @Builder
  Section4() {
    Column() {
      Text('4. 用户个人信息保护')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('4.1 保护用户个人信息是本软件的一项基本原则，本软件将按照隐私政策的规定收集、使用、存储和分享您的个人信息。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('4.2 本软件不会将您的个人信息向任何第三方公开、透露，但法律法规规定或行政、司法机关要求的情况除外。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('4.3 详细的个人信息保护政策请查阅《隐私政策》。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 5. 用户行为规范
  @Builder
  Section5() {
    Column() {
      Text('5. 用户行为规范')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('用户在使用本软件过程中，应遵守法律法规，维护互联网秩序和安全，不得实施以下行为：')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('a) 发布、传播违法信息、虚假信息、骚扰信息等不良信息；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 4 })

      Text('b) 侵犯他人知识产权、商业秘密或其他合法权益；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 4 })

      Text('c) 利用本软件进行洗钱、赌博、诈骗等违法犯罪活动；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 4 })

      Text('d) 对软件进行反向工程、反向编译、反向汇编等；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 4 })

      Text('e) 传播病毒、木马或其他恶意代码；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 4 })

      Text('f) 其他违反法律法规或危害网络安全的行为。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 6. 免责声明
  @Builder
  Section6() {
    Column() {
      Text('6. 免责声明')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('6.1 本软件不对因用户误操作、设备故障、网络中断等导致的记账数据丢失承担责任。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('6.2 本软件提供的记账分析仅供参考，不构成任何投资建议或财务建议。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('6.3 本软件不保证服务完全不受干扰、及时、安全、可靠或无错误，对服务的及时性、安全性、准确性不作担保。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 7. 知识产权
  @Builder
  Section7() {
    Column() {
      Text('7. 知识产权')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('7.1 本软件的一切著作权、商标权、专利权、商业秘密等知识产权，以及相关的所有信息内容均受法律法规保护。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('7.2 未经本软件书面同意，用户不得以任何形式复制、修改、传播、出租、出售本软件的内容。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 8. 协议修改和终止
  @Builder
  Section8() {
    Column() {
      Text('8. 协议修改和终止')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('8.1 本软件有权随时修改本协议条款，修改后的协议将在应用内公布。如用户不同意修改后的协议，应停止使用本软件。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('8.2 如用户违反本协议，本软件有权终止对用户的服务，并保留追究法律责任的权利。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 9. 法律适用和争议解决
  @Builder
  Section9() {
    Column() {
      Text('9. 法律适用和争议解决')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('9.1 本协议的订立、执行和解释及争议的解决均适用中华人民共和国法律。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('9.2 如双方就本协议内容或其执行发生任何争议，双方应友好协商解决；协商不成时，任何一方均有权向本软件所在地有管辖权的人民法院提起诉讼。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('9.3 联系方式：1714166049@qq.com')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 底部版权
  @Builder
  AgreementFooter() {
    Text('— 感谢您对鸭梨记账的信任与支持 —')
      .fontSize(12)
      .fontColor('#999999')
      .margin({ top: 24, bottom: 32 })
      .width('100%')
      .textAlign(TextAlign.Center)
  }
}