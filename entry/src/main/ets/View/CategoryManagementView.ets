import {
  ColorMain, ColorBg, ColorText, ColorSubText,
  RadiusBig, RadiusButton, ColorExpense, ColorIncome, ColorBorder, ColorCard, RadiusSmall,
  ColorMainBg
} from '../common/CommonStyle';
import { dataService } from '../common/DataService';
import { CategoryItem } from '../models/CategoryModel';
import { Storage } from '../common/StorageManager';
import promptAction from '@ohos.promptAction';

@Component
struct CategoryManagementView {
  @State isIncome: boolean = false;
  @State categories: CategoryItem[] = [];
  @State isShowAddDialog: boolean = false;

  // 新增分类的临时状态
  @State newCatName: string = '';
  @State selectedColor: string = '#F6C344';

  // 预设的可选颜色库
  private colorList: string[] = ['#F6C344', '#FF9500', '#AF52DE', '#007AFF', '#FF2D55', '#34C759', '#5856D6', '#FF3B30', '#5AC8FA', '#E07A5F'];

  // 所有系统内置分类都不可删除（c1-c9 都是系统分类）
  private readonly SYSTEM_CATEGORY_IDS: string[] = [
    'c1', 'c2', 'c3', 'c4', 'c5', 'c6', 'c7', 'c8', 'c9'
  ];

  aboutToAppear() {
    this.loadCategories();
  }

  async loadCategories() {
    const userInfo = Storage.getUserInfo();
    const uid = userInfo?.userId || '';
    this.categories = await dataService.getCategories(this.isIncome, uid);
  }

  // 检查是否为系统内置分类（不可删除）
  isSystemCategory(id: string): boolean {
    return this.SYSTEM_CATEGORY_IDS.includes(id);
  }

  // 处理删除分类
  async deleteCategory(id: string) {
    const category = this.categories.find(cat => cat.id === id);
    if (!category) {
      console.error('未找到分类:', id);
      return;
    }

    const userInfo = Storage.getUserInfo();
    if (!userInfo?.userId) {
      promptAction.showToast({ message: '请先登录' });
      return;
    }

    // 系统内置分类不可删除
    if (this.isSystemCategory(id)) {
      promptAction.showToast({ message: '系统内置分类不可删除' });
      return;
    }

    // 确定当前类型对应的兜底分类 ID 和名称
    const fallbackId = this.isIncome ? 'c9' : 'c8';
    const fallbackName = this.isIncome ? '其他收入' : '其他支出';

    console.info(`准备删除分类: ${category.name} (${id}), 兜底分类: ${fallbackName} (${fallbackId})`);

    // 检查该分类下是否有账单
    const allBills = await dataService.getBillsByUserId(userInfo.userId);
    const hasBills = allBills.some(bill => bill.category === id);

    console.info(`该分类下是否有账单: ${hasBills}`);

    if (hasBills) {
      AlertDialog.show({
        title: '确认删除',
        message: `分类「${category.name}」下已有账单，删除后将归类到「${fallbackName}」。\n\n是否确认删除？`,
        primaryButton: { value: '取消', action: () => {} },
        secondaryButton: {
          value: '确认删除',
          fontColor: ColorExpense,
          action: async () => {
            await this.performDeleteCategory(id, fallbackId, userInfo.userId);
          }
        }
      });
    } else {
      AlertDialog.show({
        title: '确认删除',
        message: `确定要删除分类「${category.name}」吗？`,
        primaryButton: { value: '取消', action: () => {} },
        secondaryButton: {
          value: '确认删除',
          fontColor: ColorExpense,
          action: async () => {
            await this.performDeleteCategory(id, fallbackId, userInfo.userId);
          }
        }
      });
    }
  }

  // 执行删除分类
  async performDeleteCategory(id: string, fallbackId: string, userId: string) {
    try {
      console.info(`开始删除分类: ${id}, 兜底分类: ${fallbackId}`);

      const success = await dataService.deleteCategory(id, fallbackId, userId);

      console.info(`删除结果: ${success}`);

      if (success) {
        // 先从本地列表中移除该分类（立即更新 UI）
        const newCategoryList = this.categories.filter(cat => cat.id !== id);
        this.categories = [...newCategoryList];

        // 刷新全局账单（因为分类可能被迁移到其他分类）
        const updatedBills = await dataService.getBillsByUserId(userId);
        AppStorage.setOrCreate('globalBills', updatedBills);

        // 重新从数据库加载一次确保同步
        await this.loadCategories();

        promptAction.showToast({ message: '删除成功' });
      } else {
        promptAction.showToast({ message: '删除失败，请稍后重试' });
      }
    } catch (error) {
      console.error('删除分类失败', error);
      promptAction.showToast({ message: '删除失败' });
    }
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Bottom }) {
        Column() {
          // 1. 自定义导航栏
          Row() {
            Text('←')
              .fontSize(22)
              .fontColor(ColorText)
              .onClick(() => {
                Storage.getNavigation().pop({ result: { needRefresh: true } }, true);
              })
            Text('分类管理')
              .fontSize(18)
              .fontWeight(700)
              .fontColor(ColorText)
              .margin({ left: 16 })
            Blank()
          }
          .width('100%')
          .padding({ top: 48, bottom: 16, left: 20, right: 20 })
          .backgroundColor(Color.White)

          // 2. 类型选择器
          Row({ space: 12 }) {
            Text('支出')
              .fontSize(13)
              .fontWeight(!this.isIncome ? 600 : 400)
              .fontColor(!this.isIncome ? Color.White : ColorSubText)
              .padding({ left: 20, right: 20, top: 8, bottom: 8 })
              .backgroundColor(!this.isIncome ? ColorExpense : ColorMainBg)
              .borderRadius(20)
              .onClick(() => {
                animateTo({ duration: 200 }, () => {
                  this.isIncome = false;
                  this.loadCategories();
                });
              })

            Text('收入')
              .fontSize(13)
              .fontWeight(this.isIncome ? 600 : 400)
              .fontColor(this.isIncome ? Color.White : ColorSubText)
              .padding({ left: 20, right: 20, top: 8, bottom: 8 })
              .backgroundColor(this.isIncome ? ColorIncome : ColorMainBg)
              .borderRadius(20)
              .onClick(() => {
                animateTo({ duration: 200 }, () => {
                  this.isIncome = true;
                  this.loadCategories();
                });
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 16, bottom: 16 })

          // 3. 分类列表
          if (this.categories.length === 0) {
            Column() {
              Text('📋')
                .fontSize(56)
                .opacity(0.5)
                .margin({ bottom: 12 })
              Text('暂无分类')
                .fontSize(15)
                .fontColor(ColorSubText)
              Text('点击下方按钮添加分类')
                .fontSize(12)
                .fontColor(ColorSubText)
                .margin({ top: 4 })
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          } else {
            List({ space: 12 }) {
              ForEach(this.categories, (item: CategoryItem) => {
                ListItem() {
                  Row() {
                    // 颜色圆点 + 分类首字
                    Stack() {
                      Circle({ width: 44, height: 44 })
                        .fill(`${item.color}15`)
                      Text(item.name.substring(0, 1))
                        .fontSize(20)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(this.isIncome ? ColorIncome : ColorExpense)
                    }
                    .margin({ right: 16 })

                    Column() {
                      Text(item.name)
                        .fontSize(15)
                        .fontWeight(500)
                        .fontColor(ColorText)
                      Text(this.isIncome ? '收入' : '支出')
                        .fontSize(11)
                        .fontColor(ColorSubText)
                        .margin({ top: 4 })
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)

                    // 系统分类显示锁图标（不可删除），自定义分类显示删除按钮
                    if (this.isSystemCategory(item.id)) {
                      Text('🔒')
                        .fontSize(16)
                        .fontColor(ColorSubText)
                        .opacity(0.5)
                    } else {
                      Text('🗑️')
                        .fontSize(18)
                        .fontColor(ColorSubText)
                        .onClick(() => {
                          this.deleteCategory(item.id);
                        })
                    }
                  }
                  .width('100%')
                  .padding(16)
                  .backgroundColor(ColorCard)
                  .borderRadius(RadiusSmall)
                  .border({ width: 1, color: ColorBorder })
                }
              }, (item: CategoryItem) => item.id)
            }
            .width('92%')
            .scrollBar(BarState.Off)
            .layoutWeight(1)
            .padding({ top: 8, bottom: 80 })
            .edgeEffect(EdgeEffect.Spring)
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor(ColorBg)

        // 4. 底部添加按钮
        Button('+ 添加新分类')
          .width('88%')
          .height(48)
          .margin({ bottom: 32 })
          .backgroundColor(ColorMain)
          .borderRadius(RadiusButton)
          .fontColor(Color.White)
          .fontSize(15)
          .fontWeight(600)
          .shadow({ radius: 8, color: `${ColorMain}40`, offsetY: 4 })
          .onClick(() => {
            this.newCatName = '';
            this.selectedColor = '#F6C344';
            this.isShowAddDialog = true;
          })

        // 5. 新增分类面板
        if (this.isShowAddDialog) {
          this.AddCategoryPanel()
        }
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }

  @Builder
  AddCategoryPanel() {
    Column() {
      Blank()
        .onClick(() => {
          this.isShowAddDialog = false;
        })
        .layoutWeight(1)

      Column({ space: 20 }) {
        Row()
          .width(40)
          .height(4)
          .backgroundColor(ColorBorder)
          .borderRadius(2)
          .margin({ top: 12 })

        Text('新增分类')
          .fontSize(18)
          .fontWeight(700)
          .fontColor(ColorText)
          .margin({ top: 4 })

        Row() {
          // 颜色预览圆点 + 首字
          Stack() {
            Circle({ width: 60, height: 60 })
              .fill(`${this.selectedColor}15`)
            Text(this.newCatName ? this.newCatName.substring(0, 1) : '📋')
              .fontSize(28)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.isIncome ? ColorIncome : ColorExpense)
          }

          TextInput({ placeholder: '分类名称', text: this.newCatName })
            .layoutWeight(1)
            .margin({ left: 15 })
            .height(48)
            .backgroundColor('#F5F5F5')
            .borderRadius(12)
            .padding({ left: 12 })
            .onChange((v: string) => {
              this.newCatName = v;
            })
        }
        .width('100%')

        Divider().color(ColorBorder).margin({ top: 4, bottom: 4 })

        Text('选择颜色')
          .width('100%')
          .fontSize(14)
          .fontWeight(500)
          .fontColor(ColorText)
          .margin({ top: 4 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
          ForEach(this.colorList, (color: string) => {
            Circle({ width: 36, height: 36 })
              .fill(color)
              .border({ width: this.selectedColor === color ? 3 : 0, color: Color.White })
              .shadow({ radius: 4, color: `${color}80`, offsetY: 2 })
              .margin({ right: 12, bottom: 8 })
              .onClick(() => {
                this.selectedColor = color;
              })
          })
        }
        .width('100%')

        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(48)
            .backgroundColor('#F0F0F0')
            .fontColor(ColorSubText)
            .borderRadius(RadiusButton)
            .onClick(() => {
              this.isShowAddDialog = false;
            })

          Button('保存')
            .layoutWeight(1)
            .height(48)
            .backgroundColor(this.newCatName.trim() ? ColorMain : '#E0E0E0')
            .fontColor(Color.White)
            .borderRadius(RadiusButton)
            .enabled(this.newCatName.trim() !== '')
            .onClick(async () => {
              if (this.newCatName.trim() === '') return;

              const userInfo = Storage.getUserInfo();
              if (!userInfo || !userInfo.userId) return;

              const newCat = new CategoryItem(
                Date.now().toString(),
                this.newCatName.trim(),
                '',
                this.selectedColor,
                this.isIncome,
                userInfo.userId
              );

              try {
                await dataService.addCategory(newCat, userInfo.userId);
                this.newCatName = '';
                this.isShowAddDialog = false;
                await this.loadCategories();
              } catch (error) {
                console.error('添加分类失败', error);
              }
            })
        }
        .width('100%')
        .margin({ top: 8, bottom: 20 })
      }
      .padding({ left: 20, right: 20, bottom: 20 })
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.4)')
  }
}

@Builder
export function CategoryManagementViewBuilder() {
  CategoryManagementView()
}