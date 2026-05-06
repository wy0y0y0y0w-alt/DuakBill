// ProgressDialog.ets
import { ColorCard, ColorMain, ColorText, ColorSubText, RadiusBig, ColorMainBg } from '../common/CommonStyle';

@CustomDialog
export struct ProgressDialog {
  controller: CustomDialogController;
  @State title: string = '加载中...';
  @State message: string = '';
  @State progress: number = 0;  // 0-100
  @State isSuccess: boolean = false;
  @State isError: boolean = false;
  @State errorMessage: string = '';

  // 更新进度
  public updateProgress(value: number, msg?: string): void {
    this.progress = value;
    if (msg) {
      this.message = msg;
    }
  }

  // 设置成功
  public setSuccess(msg: string): void {
    this.isSuccess = true;
    this.message = msg;
    this.progress = 100;
    setTimeout(() => {
      this.controller.close();
    }, 1500);
  }

  // 设置失败
  public setError(msg: string): void {
    this.isError = true;
    this.errorMessage = msg;
    setTimeout(() => {
      this.controller.close();
    }, 2000);
  }

  // 重置状态
  public reset(): void {
    this.progress = 0;
    this.isSuccess = false;
    this.isError = false;
    this.message = '';
    this.errorMessage = '';
  }

  build() {
    Column({ space: 20 }) {
      // 图标
      if (this.isSuccess) {
        Column() {
          Text('✓')
            .fontSize(48)
            .fontColor('#4CAF50')
        }
        .width(70)
        .height(70)
        .borderRadius(35)
        .backgroundColor('rgba(76, 175, 80, 0.1)')
        .justifyContent(FlexAlign.Center)
      } else if (this.isError) {
        Column() {
          Text('✗')
            .fontSize(48)
            .fontColor('#FF3B30')
        }
        .width(70)
        .height(70)
        .borderRadius(35)
        .backgroundColor('rgba(255, 59, 48, 0.1)')
        .justifyContent(FlexAlign.Center)
      } else {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(ColorMain)
        }
        .width(70)
        .height(70)
        .borderRadius(35)
        .backgroundColor(ColorMainBg)
        .justifyContent(FlexAlign.Center)
      }

      // 标题
      Text(this.isSuccess ? '成功' : (this.isError ? '失败' : this.title))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.isError ? '#FF3B30' : ColorText)

      // 消息内容
      if (this.isError) {
        Text(this.errorMessage)
          .fontSize(14)
          .fontColor('#FF3B30')
          .textAlign(TextAlign.Center)
          .margin({ top: 8 })
      } else {
        Text(this.message)
          .fontSize(14)
          .fontColor(ColorSubText)
          .textAlign(TextAlign.Center)
          .margin({ top: 8 })
      }

      // 进度条（仅在加载中显示）
      if (!this.isSuccess && !this.isError) {
        Column({ space: 8 }) {
          Progress({
            value: this.progress,
            total: 100,
            type: ProgressType.Linear
          })
            .width('100%')
            .height(6)
            .color(ColorMain)
            .backgroundColor(ColorMainBg)

          Text(`${Math.floor(this.progress)}%`)
            .fontSize(12)
            .fontColor(ColorSubText)
        }
        .width('100%')
        .margin({ top: 8 })
      }
    }
    .padding(24)
    .backgroundColor(ColorCard)
    .borderRadius(RadiusBig)
    .width('80%')
    .alignItems(HorizontalAlign.Center)
  }
}