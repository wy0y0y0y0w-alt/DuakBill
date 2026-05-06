import {
  ColorMain,
  ColorBg,
  ColorText,
  ColorSubText,
  RadiusButton
} from '../common/CommonStyle';
import { Storage } from '../common/StorageManager';
import { Feedback } from '../models/Feedback';
import { CloudDbCommon } from '../utils/CloudDbCommon';

@Entry
@Component
struct FeedbackView {
  @State feedbackContent: string = '';
  @State contactInfo: string = '';
  @State isSubmitting: boolean = false;

  private maxLength: number = 500;
  private db: CloudDbCommon = new CloudDbCommon('Duck');

  // 生成唯一ID
  private generateId(): string {
    const timestamp = Date.now();
    const random = Math.random().toString(36).substring(2, 10);
    return `fb_${timestamp}_${random}`;
  }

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
          Text('意见反馈').fontSize(18).fontWeight(700).margin({ left: 8 })
          Blank()
        }
        .width('100%')
        .padding({ top: 40, bottom: 16, left: 10, right: 20 })

        // 2. 反馈内容输入区
        Column({ space: 12 }) {
          Text('反馈内容')
            .fontSize(15)
            .fontWeight(500)
            .fontColor(ColorText)
            .alignSelf(ItemAlign.Start)

          TextArea({ placeholder: '请描述您遇到的问题或建议...', text: this.feedbackContent })
            .height(180)
            .backgroundColor('#F5F5F5')
            .borderRadius(12)
            .padding(12)
            .fontSize(14)
            .onChange((value: string) => {
              if (value.length <= this.maxLength) {
                this.feedbackContent = value;
              }
            })

          Row() {
            Text(`已输入 ${this.feedbackContent.length} / ${this.maxLength} 字`)
              .fontSize(12)
              .fontColor(ColorSubText)
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
        }
        .width('90%')
        .margin({ top: 20 })

        // 3. 联系方式（选填）
        Column({ space: 12 }) {
          Text('联系方式（选填）')
            .fontSize(15)
            .fontWeight(500)
            .fontColor(ColorText)
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '手机号 / 邮箱 / 微信号', text: this.contactInfo })
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(12)
            .padding({ left: 12, right: 12 })
            .fontSize(14)
            .onChange((value: string) => {
              this.contactInfo = value;
            })

          Text('方便我们联系您，建议填写')
            .fontSize(12)
            .fontColor(ColorSubText)
            .alignSelf(ItemAlign.Start)
        }
        .width('90%')
        .margin({ top: 24 })

        // 4. 提交按钮
        Button(this.isSubmitting ? '提交中...' : '提交反馈')
          .width('90%')
          .height(48)
          .margin({ top: 40 })
          .backgroundColor(this.feedbackContent.trim() ? ColorMain : '#E0E0E0')
          .borderRadius(RadiusButton)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(600)
          .enabled(this.feedbackContent.trim() !== '' && !this.isSubmitting)
          .onClick(async () => {
            if (!this.feedbackContent.trim()) return;

            this.isSubmitting = true;

            try {
              // 获取当前用户信息
              const userInfo = Storage.getUserInfo();

              // 创建反馈对象
              const feedback = new Feedback();
              feedback.id = this.generateId();
              feedback.userId = userInfo?.userId || '';
              feedback.content = this.feedbackContent.trim();
              // 如果有联系方式，拼接到内容后面
              if (this.contactInfo.trim()) {
                feedback.content = `${this.feedbackContent.trim()}\n[联系方式：${this.contactInfo.trim()}]`;
              }
              feedback.createTime = new Date();
              feedback.status = 0; // 0-未处理

              // 保存到云数据库
              await this.db.upsertOne<Feedback>('Feedback', feedback);

              // 提示成功
              AlertDialog.show({
                title: '提交成功',
                message: '感谢您的反馈，我们会认真处理！',
                primaryButton: {
                  value: '知道了',
                  action: () => {
                    Storage.getNavigation().pop();
                  }
                }
              });
            } catch (error) {
              console.error('提交反馈失败：', error);
              AlertDialog.show({
                title: '提交失败',
                message: '请稍后重试',
                primaryButton: {
                  value: '知道了',
                  action: () => {}
                }
              });
            } finally {
              this.isSubmitting = false;
            }
          })

        Blank()
      }
      .width('100%')
      .height('100%')
      .backgroundColor(ColorBg)
    }
    .hideTitleBar(true)
  }
}

@Builder
export function FeedbackViewBuilder() {
  FeedbackView()
}