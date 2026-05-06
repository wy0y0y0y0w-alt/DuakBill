import {
  ColorMain,
  ColorBg,
  ColorText,
  ColorSubText,
  RadiusBig
} from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import { router } from '@kit.ArkUI';

@Entry
@Component
struct AboutView {
  private appVersion: string = '1.0.0';
  private developer: string = '账单鸭团队';

  build() {
    NavDestination() {
      Column() {
        // 1. 自定义导航栏
        Row() {
          Image($r('app.media.Left_back'))
            .width(20)
            .onClick(() => {
              Storage.getNavigation().pop({ result: { needRefresh: true } }, true);
            })
          Text('关于我们').fontSize(18).fontWeight(700).margin({ left: 8 })
          Blank()
        }
        .width('100%')
        .padding({ top: 40, bottom: 10, left: 10, right: 20 })

        // 2. Logo 区域
        Column() {
          Image($r('app.media.NewLoge_qian')) // 确保你有 app_icon 资源
            .width(100)
            .height(100)
            .borderRadius(20)
            .shadow({ radius: 10, color: '#20000000', offsetY: 5 })

          Text('账单鸭')
            .fontSize(24)
            .fontWeight(700)
            .fontColor(ColorText)
            .margin({ top: 16 })

          Text(`Version ${this.appVersion}`)
            .fontSize(14)
            .fontColor(ColorSubText)
            .margin({ top: 4 })
        }
        .width('100%')
        .padding({ top: 60, bottom: 60 })

        // 3. 信息列表
        Column() {
          this.InfoRow('意见反馈', '')
          this.InfoRow('联系我们', '')
          this.InfoRow('用户协议', '')
          this.InfoRow('隐私政策', '')
        }
        .width('90%')
        .backgroundColor(Color.White)
        .borderRadius(RadiusBig)
        .padding({ left: 16, right: 16 })

        Blank() // 将版权信息推到底部

        // 4. 底部版权声明
        Column() {
          Text('Copyright © 2026 Account Duck.')
            .fontSize(12)
            .fontColor(ColorSubText)
          Text('All Rights Reserved.')
            .fontSize(12)
            .fontColor(ColorSubText)
            .margin({ top: 4 })
        }
        .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 40 })
      .backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }

  @Builder InfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(ColorText)
      Blank()
      if (value) {
        Text(value)
          .fontSize(14)
          .fontColor(ColorSubText)
      } else {
        Text('❯')
          .fontSize(14)
          .fontColor('#CCCCCC')
      }
    }
    .width('100%')
    .height(60)
    .border({ width: { bottom: 1 }, color: '#F5F5F5' })
    .onClick(() => {
      switch (label) {
        case '意见反馈':
          Storage.getNavigation().pushPath({
            name: "FeedbackView",
            param: [],
            onPop: () => {}
          });
          break;  // 添加 break
        case '联系我们':
          Storage.getNavigation().pushPath({
            name: "ContactView",
            param: [],
            onPop: () => {}
          });
          break;  // 添加 break
        case '用户协议':
          router.pushUrl({url:'pages/UserAgreementView'})
          break;
        case '隐私政策':
          router.pushUrl({url:'pages/PrivacyPolicyView'})
          break;
        default:
          break;
      }
    })
  }
}

@Builder
export function AboutViewBuilder() {
  AboutView()
}