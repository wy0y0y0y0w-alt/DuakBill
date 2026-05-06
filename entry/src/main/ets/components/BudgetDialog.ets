import { ColorCard, ColorMain, ColorMainBg, ColorText,
  RadiusBig,
  RadiusButton, RadiusSmall } from '../common/CommonStyle';
import { promptAction } from '@kit.ArkUI';
import { PreferencesUtil } from '@pura/harmony-utils';

@CustomDialog
export struct BudgetDialog {
  controller: CustomDialogController;
  @StorageLink('globalBudget') budget: number = 3000;

  @State inputValue: string = '';

  aboutToAppear() {
    this.inputValue = this.budget.toString();
  }

  build() {
    Column({ space: 18 }) {
      Text('设置预算')
        .fontSize(20)
        .fontWeight(600)
        .fontColor(ColorText)

      TextInput({ placeholder: '请输入预算金额', text: this.inputValue })
        .type(InputType.Number)
        .fontSize(28)
        .fontWeight(700)
        .fontColor(ColorMain)
        .textAlign(TextAlign.Center)
        .backgroundColor(ColorMainBg)
        .height(60)
        .borderRadius(RadiusSmall)
        .onChange((v: string) => this.inputValue = v)

      Button('保存')
        .width('100%')
        .height(50)
        .backgroundColor(ColorMain)
        .borderRadius(RadiusButton)
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(600)
        .onClick(() => {
          const newBudget = parseInt(this.inputValue);
          if (!isNaN(newBudget) && newBudget > 0) {
            this.budget = newBudget;
            // 持久化保存
            PreferencesUtil.putSync('globalBudget', newBudget);
            this.controller.close();
            promptAction.showToast({ message: `预算已设置为 ¥${newBudget}` });
          } else {
            promptAction.showToast({ message: '请输入有效的金额' });
          }
        })
    }
    .padding(24)
    .backgroundColor(ColorCard)
    .borderRadius(RadiusBig)
  }
}