import {
  ColorMain,
  ColorBg,
  ColorText,
  ColorSubText,
  RadiusBig
} from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import copyUtil from '../utils/CopyTextUilt';
import { makePhoneCall } from '../utils/UniversalUtil';

@Entry
@Component
struct ContactView {
  // 联系方式数据
  private contactList: ContactItem[] = [
    {
      icon: '📧',
      title: 'QQ邮箱',
      value: '1714166049@qq.com',
      action: 'copy'
    },
    {
      icon: '👨‍💻',
      title: '客服QQ号',
      value: '1714166049',
      action: 'copy'
    },
    {
      icon: '📞',
      title: '客服热线',
      value: '13284343885',
      action: 'copy'
    }
  ];

  build() {
    NavDestination() {
      Column() {
        // 1. 自定义导航栏
        Row() {
          Image($r('app.media.Left_back'))
            .width(20)
            .onClick(() => {
              Storage.getNavigation().pop();
            })
          Text('联系我们').fontSize(18).fontWeight(700).margin({ left: 8 })
          Blank()
        }
        .width('100%')
        .padding({ top: 40, bottom: 16, left: 10, right: 20 })

        // 2. Logo 和简介
        Column() {
          Image($r('app.media.NewLoge_qian'))
            .width(80)
            .height(80)
            .borderRadius(20)
            .margin({ top: 20 })

          Text('鸭梨记账')
            .fontSize(22)
            .fontWeight(700)
            .fontColor(ColorText)
            .margin({ top: 12 })

          Text('简单实用的记账工具')
            .fontSize(14)
            .fontColor(ColorSubText)
            .margin({ top: 4 })
        }
        .width('100%')
        .margin({ bottom: 20 })

        // 3. 联系方式列表
        Column({ space: 0 }) {
          ForEach(this.contactList, (item: ContactItem) => {
            this.ContactItemRow(item)
          })
        }
        .width('90%')
        .backgroundColor(Color.White)
        .borderRadius(RadiusBig)
        .margin({ top: 20 })

        // 4. 在线客服入口
        Column() {
          Text('在线客服')
            .fontSize(16)
            .fontWeight(500)
            .fontColor(ColorText)
            .margin({ bottom: 8 })

          Text('工作日 9:00 - 18:00')
            .fontSize(12)
            .fontColor(ColorSubText)

          Button('联系在线客服')
            .width('80%')
            .height(44)
            .margin({ top: 16 })
            .backgroundColor(ColorMain)
            .borderRadius(24)
            .fontColor(Color.White)
            .fontSize(15)
            .onClick(() => {
              // 跳转到在线客服（如网页或小程序）
              makePhoneCall('13284343885')
            })
        }
        .width('90%')
        .padding({ top: 24, bottom: 24 })
        .backgroundColor(Color.White)
        .borderRadius(RadiusBig)
        .margin({ top: 16 })

        Blank()

        // 5. 底部信息
        Text('客服热线请在工作时间拨打')
          .fontSize(12)
          .fontColor(ColorSubText)
          .margin({ bottom: 30 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }

  @Builder
  ContactItemRow(item: ContactItem) {
    Row() {
      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(15)
          .fontWeight(500)
          .fontColor(ColorText)
          .alignSelf(ItemAlign.Start)

        Text(item.value)
          .fontSize(13)
          .fontColor(ColorSubText)
          .alignSelf(ItemAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 复制按钮
      Row({ space: 4 }) {
        Text('复制')
          .fontSize(13)
          .fontColor(ColorMain)
      }
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#F0F0F0')
      .borderRadius(16)
      .onClick(() => {
        // 复制到剪贴板
        copyUtil.copyText(item.value)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }
}

// 联系方式数据模型
interface ContactItem {
  icon: string;
  title: string;
  value: string;
  action: string;
}

@Builder
export function ContactViewBuilder() {
  ContactView()
}