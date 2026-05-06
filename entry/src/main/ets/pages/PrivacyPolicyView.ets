import { router } from "@kit.ArkUI"

@Builder
export function PrivacyPolicyBuilder(name: string) {
  PrivacyPolicyView()
}

@Entry
@Component
export struct PrivacyPolicyView {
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
        Text('隐私政策')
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
          this.PrivacyHeader()
          this.Section1()
          this.Section2()
          this.Section3()
          this.Section4()
          this.Section5()
          this.Section6()
          this.Section7()
          this.PrivacyFooter()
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

  // 头部标题和日期
  @Builder
  PrivacyHeader() {
    Column() {
      Text('隐私政策')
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

      // 引言
      Text('欢迎您使用鸭梨记账软件与相关服务。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 12 })
        .textAlign(TextAlign.Start)

      Text('鸭梨记账尊重并保护所有使用服务用户的个人隐私权。为了给您提供更准确、更丰富的服务，鸭梨记账会按照本隐私权政策的规定使用您的个人信息。鸭梨记账将以高度的勤勉、审慎义务对待这些信息。除本隐私权政策另有规定外，在未征得您事先许可的情况下，鸭梨记账不会将这些信息对外披露或向第三方提供。鸭梨记账会不时更新本隐私权政策。您在同意鸭梨记账App隐私政策之时，即视为您已经同意本隐私权政策全部内容。本隐私权政策属于鸭梨记账App服务使用协议的一部分。请您在开始使用各项业务功能前，请务必先仔细阅读、充分理解隐私政策条款，若您是未满18周岁的未成年人，您应在您的监护人监护、指导下并获得监护人同意的情况下，认真阅读并同意本协议条款。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 16 })
        .textAlign(TextAlign.Start)
    }
    .width('100%')
  }

  // 1. 适用范围
  @Builder
  Section1() {
    Column() {
      Text('1. 适用范围')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('a) 在您注册鸭梨记账App帐号时，您根据鸭梨记账App要求提供的个人注册信息；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('b) 在您使用鸭梨记账App网络服务，或访问鸭梨记账App平台网页时，鸭梨记账App自动接收并记录的您的浏览信息，包括但不限于您的IP地址、浏览器的类型、使用的语言、访问日期和时间、软硬件特征信息及您需求的网页记录等数据；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('c) 鸭梨记账App通过合法途径从商业伙伴处取得的用户个人数据。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 12 })

      Text('您了解并同意，以下信息不适用本隐私权政策：')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('a) 您在使用鸭梨记账App平台提供的搜索服务时输入的关键字信息；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('b) 鸭梨记账App收集到的您在鸭梨记账App发布的有关信息数据，包括但不限于参与活动、成交信息及评价详情；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('c) 违反法律规定或违反鸭梨记账App规则行为及鸭梨记账App已对您采取的措施。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 2. 信息使用
  @Builder
  Section2() {
    Column() {
      Text('2. 信息使用')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('a) 鸭梨记账不会向任何无关第三方提供、出售、出租、分享或交易您的个人信息，除非事先得到您的许可，或该第三方和鸭梨记账（含鸭梨记账关联公司）单独或共同为您提供服务，且在该服务结束后，其将被禁止访问包括其以前能够访问的所有这些资料。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('b) 鸭梨记账App亦不允许任何第三方以任何手段收集、编辑、出售或者无偿传播您的个人信息。任何鸭梨记账平台用户如从事上述活动，一经发现，鸭梨记账有权立即终止与该用户的服务协议。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('c) 为服务用户的目的，鸭梨记账可能通过使用您的个人信息，进行登录校验、浏览记录等交互功能，这些信息限于产品的功能和服务，或者与鸭梨记账合作伙伴共享信息以便更好的提供产品和服务（后者需要您的事先同意）。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 3. 信息披露
  @Builder
  Section3() {
    Column() {
      Text('3. 信息披露')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('在如下情况下，鸭梨记账将依据您的个人意愿或法律的规定全部或部分的披露您的个人信息：')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('a) 经您事先同意，向第三方披露；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('b) 为提供您所要求的产品和服务，而必须和第三方分享您的个人信息；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('c) 根据法律的有关规定，或者行政或司法机构的要求，向第三方或者行政、司法机构披露；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('d) 如您出现违反中国有关法律、法规或者鸭梨记账App服务协议或相关规则的情况，需要向第三方披露；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('e) 如您是适格的知识产权投诉人并已提起投诉，应被投诉人要求，向被投诉人披露，以便双方处理可能的权利纠纷；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('f) 在鸭梨记账App平台上创建的某一交易中，如交易任何一方履行或部分履行了交易义务并提出信息披露请求的，鸭梨记账App有权决定向该用户提供其交易对方的联络方式等必要信息，以促成交易的完成或纠纷的解决；')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('g) 其它鸭梨记账App根据法律、法规或者网站政策认为合适的披露。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 4. 信息存储和交换
  @Builder
  Section4() {
    Column() {
      Text('4. 信息存储和交换')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('鸭梨记账App收集的有关您的信息和资料将保存在鸭梨记账App及（或）其关联公司的服务器上，这些信息和资料可能传送至您所在国家、地区或鸭梨记账App收集信息和资料所在地的境外并在境外被访问、存储和展示。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 5. 信息安全
  @Builder
  Section5() {
    Column() {
      Text('5. 信息安全')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('a) 鸭梨记账App帐号均有安全保护功能，请妥善保管您的用户名及密码信息。鸭梨记账App将通过对用户密码进行加密等安全措施确保您的信息不丢失，不被滥用和变造。尽管有前述安全措施，但同时也请您注意在信息网络上不存在"完善的安全措施"。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('b) 在使用鸭梨记账App网络服务进行网上交易时，您不可避免的要向交易对方或潜在的交易对方披露自己的个人信息，如联络方式或者邮政地址。请您妥善保护自己的个人信息，仅在必要的情形下向他人提供。如您发现自己的个人信息泄密，尤其是鸭梨记账App用户名及密码发生泄露，请您立即联络鸭梨记账客服，以便鸭梨记账采取相应措施。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 6. 隐私收集
  @Builder
  Section6() {
    Column() {
      Text('6. 隐私收集')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('为了保障您使用鸭梨记账的产品或服务时系统的稳定性和安全性，防止您的个人信息被非法获取，更准确地预防欺诈和保护账号安全，鸭梨记账也会收集您的设备信息用于对鸭梨记账系统问题进行分析、统计流量并排查可能存在的风险，并对收集信息严格保密。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })
    }
    .width('100%')
  }

  // 7. 联系我们
  @Builder
  Section7() {
    Column() {
      Text('7. 联系我们')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 8, bottom: 4 })

      Text('如对本协议内容有任何疑问、意见或建议，您可通过登录鸭梨记账客户端内部的意见反馈功能或者发送邮件与我们联系。')
        .fontSize(14)
        .fontColor('#555555')
        .lineHeight(22)
        .width('100%')
        .margin({ bottom: 6 })

      Text('邮箱：1714166049@qq.com')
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
  PrivacyFooter() {
    Text('— 感谢您对鸭梨记账的信任 —')
      .fontSize(12)
      .fontColor('#999999')
      .margin({ top: 24, bottom: 32 })
      .width('100%')
      .textAlign(TextAlign.Center)
  }
}