import { ColorBorder, ColorExpense, ColorSubText } from '../common/CommonStyle';

@CustomDialog
struct DeleteConfirmDialog {
  controller: CustomDialogController;
  onConfirm: () => void = () => {};

  build() {
    Column() {
      Text('⚠️ 确认删除')
        .fontSize(18)
        .fontWeight(600)
        .margin({ top: 20, bottom: 12 })

      Text('该分类下还有账单记录，删除后账单将无法统计。')
        .fontSize(14)
        .fontColor(ColorSubText)
        .margin({ bottom: 20 })
        .textAlign(TextAlign.Center)

      Divider().color(ColorBorder)

      Row() {
        Text('取消')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .fontSize(16)
          .fontColor(ColorSubText)
          .padding(14)
          .onClick(() => {
            this.controller.close();
          })

        Divider().vertical(true).height(44).color(ColorBorder)

        Text('确定删除')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .fontSize(16)
          .fontWeight(600)
          .fontColor(ColorExpense)
          .padding(14)
          .onClick(() => {
            this.onConfirm();
            this.controller.close();
          })
      }
      .width('100%')
    }
    .width('80%')
    .backgroundColor(Color.White)
    .borderRadius(16)
    .padding({ left: 16, right: 16, bottom: 8 })
  }
}