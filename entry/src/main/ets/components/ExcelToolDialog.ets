import { picker } from '@kit.CoreFileKit';
import fs from '@ohos.file.fs';
import { Workbook } from '@archermind/exceljs';
import type { Worksheet, Row, Cell, CellValue } from '@archermind/exceljs';
import { BusinessError } from '@kit.BasicServicesKit';
import { dataService } from '../common/DataService';
import { Storage } from '../common/StorageManager';
import { promptAction } from '@kit.ArkUI';
import { BillItem } from '../models/BillModel';

@CustomDialog
export struct ExcelToolDialog {
  controller: CustomDialogController;
  @State isProcessing: boolean = false;
  @State tempImportList: BillItem[] = [];
  @State duplicateIds: Set<string> = new Set(); // 存储重复的账单ID
  onSuccess: () => void = () => {};

  readonly ColorSubText: string = '#999999';
  readonly ColorIncome: string = '#FF4500';
  readonly ColorExpense: string = '#000000';

  // 将 CellValue 转换为字符串
  private cellToString(cellValue: CellValue): string {
    if (cellValue === null || cellValue === undefined) {
      return '';
    }
    if (typeof cellValue === 'object') {
      return JSON.stringify(cellValue);
    }
    return cellValue.toString();
  }

  // 将 CellValue 转换为数字
  private cellToNumber(cellValue: CellValue): number {
    if (cellValue === null || cellValue === undefined) {
      return 0;
    }
    const num = Number(cellValue);
    return isNaN(num) ? 0 : num;
  }

  // 日期格式化函数
  private formatDate(cellValue: CellValue): string {
    if (!cellValue) return '';

    let date: Date;
    if (cellValue instanceof Date) {
      date = cellValue;
    } else {
      const str = this.cellToString(cellValue);
      date = new Date(str);
    }

    if (isNaN(date.getTime())) return '';

    const year: number = date.getFullYear();
    const month: string = String(date.getMonth() + 1).padStart(2, '0');
    const day: string = String(date.getDate()).padStart(2, '0');

    return `${year}-${month}-${day}`;
  }

  // 检测 Excel 格式类型
  private detectFormat(worksheet: Worksheet): string {
    const firstRow: Row = worksheet.getRow(1);
    const firstCellValue: string = this.cellToString(firstRow.getCell(1).value);

    if (firstCellValue === '账单ID') {
      console.log('检测到导出账单格式');
      return 'export';
    }

    for (let i: number = 1; i <= 30; i++) {
      const row: Row = worksheet.getRow(i);
      const cellValue: string = this.cellToString(row.getCell(1).value);
      if (cellValue === '交易时间') {
        console.log(`检测到微信账单格式，表头在第 ${i} 行`);
        return 'wechat';
      }
    }

    console.log('无法识别的文件格式');
    return 'unknown';
  }

  // 解析微信账单格式
  private parseWechatFormat(worksheet: Worksheet, userId: string): BillItem[] {
    const result: BillItem[] = [];

    let headerRowIndex: number = -1;
    for (let i: number = 1; i <= 30; i++) {
      const row: Row = worksheet.getRow(i);
      const cellValue: string = this.cellToString(row.getCell(1).value);
      if (cellValue === '交易时间') {
        headerRowIndex = i;
        break;
      }
    }

    if (headerRowIndex === -1) {
      console.log('未找到微信账单表头');
      return result;
    }

    const dataStartRow: number = headerRowIndex + 1;

    for (let i: number = dataStartRow; i <= worksheet.rowCount; i++) {
      const row: Row = worksheet.getRow(i);

      const idCell: Cell = row.getCell(9);
      const cellId: string = this.cellToString(idCell.value);

      if (cellId && cellId.trim() !== '') {
        const dateCell: Cell = row.getCell(1);
        const amountCell: Cell = row.getCell(6);
        const typeCell: Cell = row.getCell(5);
        const goodsCell: Cell = row.getCell(4);
        const originalNoteCell: Cell = row.getCell(11);

        const formattedDate: string = this.formatDate(dateCell.value);
        const amount: number = this.cellToNumber(amountCell.value);
        const typeText: string = this.cellToString(typeCell.value);
        const goods: string = this.cellToString(goodsCell.value);
        const originalNote: string = this.cellToString(originalNoteCell.value);

        let note: string = '';
        if (goods && goods !== '') {
          note = goods;
        }
        if (originalNote && originalNote !== '' && originalNote !== '/') {
          note = note ? `${note} | ${originalNote}` : originalNote;
        }

        if (typeText === '支出' && amount > 0) {
          const billRecord: BillItem = new BillItem(
            cellId,
            amount,
            '其他',
            note,
            formattedDate,
            0,
            userId
          );
          result.push(billRecord);
        }
      }
    }

    console.log(`解析微信账单完成，共 ${result.length} 条支出记录`);
    return result;
  }

  // 解析导出的账单格式
  private parseExportFormat(worksheet: Worksheet, userId: string): BillItem[] {
    const result: BillItem[] = [];

    for (let i: number = 2; i <= worksheet.rowCount; i++) {
      const row: Row = worksheet.getRow(i);

      const idCell: Cell = row.getCell(1);
      const amountCell: Cell = row.getCell(2);
      const categoryCell: Cell = row.getCell(3);
      const typeCell: Cell = row.getCell(4);
      const noteCell: Cell = row.getCell(5);
      const dateCell: Cell = row.getCell(6);

      const id: string = this.cellToString(idCell.value);
      const amount: number = this.cellToNumber(amountCell.value);
      const category: string = this.cellToString(categoryCell.value) || '其他';
      const typeText: string = this.cellToString(typeCell.value);
      const note: string = this.cellToString(noteCell.value);
      const rawDate: CellValue = dateCell.value;

      if (id && !isNaN(amount) && amount > 0) {
        const isIncome: number = typeText === '收入' ? 1 : 0;
        const formattedDate: string = this.formatDate(rawDate);

        const billRecord: BillItem = new BillItem(
          id,
          amount,
          category,
          note === '/' ? '' : note,
          formattedDate,
          isIncome,
          userId
        );

        result.push(billRecord);
      }
    }

    console.log(`解析导出账单完成，共 ${result.length} 条记录`);
    return result;
  }

  // 检查并标记重复账单
  private async checkDuplicates(bills: BillItem[]): Promise<Set<string>> {
    const user = Storage.getUserInfo();
    if (!user?.userId) return new Set();

    const existingBills = await dataService.getBillsByUserId(user.userId);
    const existingIds = new Set(existingBills.map(bill => bill.id));

    const duplicateIds = new Set<string>();
    for (const bill of bills) {
      if (existingIds.has(bill.id)) {
        duplicateIds.add(bill.id);
      }
    }

    return duplicateIds;
  }

  // 删除单条预览中的账单
  private removeFromPreview(index: number): void {
    const newList = [...this.tempImportList];
    newList.splice(index, 1);
    this.tempImportList = newList;
    promptAction.showToast({ message: '已移除该账单' });
  }

  // --- 导出逻辑 ---
  async handleExport() {
    try {
      this.isProcessing = true;
      const currentUser = Storage.getUserInfo();
      if (!currentUser?.userId) throw new Error('请先登录');

      const localBills: BillItem[] = await dataService.getBillsByUserId(currentUser.userId);
      if (localBills.length === 0) {
        promptAction.showToast({ message: '暂无账单数据' });
        this.isProcessing = false;
        return;
      }

      const workbook = new Workbook();
      const worksheet = workbook.addWorksheet('账单记录');

      worksheet.columns = [
        { header: '账单ID', key: 'id', width: 35 },
        { header: '金额', key: 'amount', width: 12 },
        { header: '分类', key: 'category', width: 15 },
        { header: '类型', key: 'type', width: 10 },
        { header: '备注', key: 'note', width: 25 },
        { header: '日期', key: 'date', width: 20 }
      ];

      localBills.forEach(bill => {
        worksheet.addRow({
          id: bill.id,
          amount: bill.amount,
          category: bill.category,
          type: bill.isIncome === 1 ? '收入' : '支出',
          note: bill.note || '',
          date: bill.date
        });
      });

      const buffer = await workbook.xlsx.writeBuffer();
      const documentPicker = new picker.DocumentViewPicker();
      const uris = await documentPicker.save({
        newFileNames: [`账单导出_${Date.now()}.xlsx`]
      });

      if (uris && uris.length > 0) {
        let file = fs.openSync(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
        fs.writeSync(file.fd, buffer);
        fs.closeSync(file);
        promptAction.showToast({ message: '导出成功' });
      }
      this.isProcessing = false;
    } catch (err) {
      this.isProcessing = false;
      promptAction.showToast({ message: '导出失败' });
    }
  }

  // --- 导入逻辑（自动适配两种格式）---
  async handlePreviewImport() {
    try {
      this.isProcessing = true;
      const currentUser = Storage.getUserInfo();
      if (!currentUser?.userId) throw new Error('请先登录');

      const documentPicker = new picker.DocumentViewPicker();
      const uris = await documentPicker.select({
        maxSelectNumber: 1,
        fileSuffixFilters: ['.xlsx']
      });

      if (!uris || uris.length === 0) {
        this.isProcessing = false;
        return;
      }

      let file = fs.openSync(uris[0], fs.OpenMode.READ_ONLY);
      let buffer = new ArrayBuffer(fs.statSync(file.fd).size);
      fs.readSync(file.fd, buffer);
      fs.closeSync(file);

      const workbook = new Workbook();
      await workbook.xlsx.load(buffer);
      const worksheet = workbook.getWorksheet(1);
      if (!worksheet) throw new Error('表格解析失败');

      const format: string = this.detectFormat(worksheet);
      let previewList: BillItem[] = [];

      if (format === 'wechat') {
        promptAction.showToast({ message: '检测到微信账单格式' });
        previewList = this.parseWechatFormat(worksheet, currentUser.userId);
      } else if (format === 'export') {
        promptAction.showToast({ message: '检测到导出账单格式' });
        previewList = this.parseExportFormat(worksheet, currentUser.userId);
      } else {
        promptAction.showToast({ message: '无法识别的文件格式' });
        this.isProcessing = false;
        return;
      }

      this.tempImportList = previewList;

      // 检查重复
      this.duplicateIds = await this.checkDuplicates(this.tempImportList);

      this.isProcessing = false;

      if (this.tempImportList.length === 0) {
        promptAction.showToast({ message: '未发现有效账单数据' });
      } else {
        const duplicateCount = this.duplicateIds.size;
        if (duplicateCount > 0) {
          promptAction.showToast({ message: `识别到 ${this.tempImportList.length} 条账单，其中 ${duplicateCount} 条已存在` });
        } else {
          promptAction.showToast({ message: `成功识别 ${this.tempImportList.length} 条账单` });
        }
      }
    } catch (err) {
      this.isProcessing = false;
      promptAction.showToast({ message: '账单解析失败' });
    }
  }

  // --- 确认导入：只导入非重复账单 ---
  async confirmSaveToDatabase() {
    this.isProcessing = true;
    try {
      const user = Storage.getUserInfo();
      if (!user?.userId) throw new Error('请先登录');

      // 获取现有账单ID集合
      const existingBills = await dataService.getBillsByUserId(user.userId);
      const existingIds = new Set(existingBills.map(bill => bill.id));

      // 过滤掉已存在的账单
      const newBills = this.tempImportList.filter(bill => !existingIds.has(bill.id));
      const duplicateCount = this.tempImportList.length - newBills.length;

      if (newBills.length === 0) {
        promptAction.showToast({ message: '所有账单已存在，无新增记录' });
        this.controller.close();
        return;
      }

      // 只导入新账单
      for (const bill of newBills) {
        await dataService.upsertBill(bill);
      }

      let message = `成功导入 ${newBills.length} 条记录`;
      if (duplicateCount > 0) {
        message += `，已跳过 ${duplicateCount} 条重复账单`;
      }
      promptAction.showToast({ message });

      // 刷新全局状态
      const updatedBills = await dataService.getBillsByUserId(user.userId);
      AppStorage.setOrCreate('globalBills', updatedBills);

      this.onSuccess();
      this.controller.close();
    } catch (e) {
      promptAction.showToast({ message: '同步至数据库失败' });
    } finally {
      this.isProcessing = false;
    }
  }

  // 账单卡片组件（带重复标记和删除功能）
  @Builder BillItemCell(item: BillItem, index: number) {
    Row() {
      Stack() {
        Circle({ width: 44, height: 44 })
          .fill(item.isIncome === 1 ? `${this.ColorIncome}15` : '#00000015')
        Text(item.category.substring(0, 1))
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(item.isIncome === 1 ? this.ColorIncome : this.ColorExpense)
      }
      .margin({ right: 16 })

      Column() {
        Row() {
          Text(item.note || (item.isIncome === 1 ? '收入' : '支出'))
            .fontSize(15)
            .fontWeight(500)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 重复标记
          if (this.duplicateIds.has(item.id)) {
            Text(' ⚠️ 已存在')
              .fontSize(11)
              .fontColor('#FF6B6B')
          }
        }

        Text(item.date)
          .fontSize(11)
          .fontColor(this.ColorSubText)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(`${item.isIncome === 1 ? '+' : '-'}${item.amount.toFixed(2)}`)
        .fontSize(17)
        .fontWeight(700)
        .fontColor(item.isIncome === 1 ? this.ColorIncome : this.ColorExpense)

      // 删除按钮
      Button('删除')
        .backgroundColor('#FF6B6B20')
        .fontColor('#FF6B6B')
        .fontSize(14)
        .borderRadius(14)
        .margin({ left: 8 })
        .onClick(() => {
          this.removeFromPreview(index);
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F8F8F8')
    .borderRadius(12)
    .margin({ bottom: 8 })
    .opacity(this.duplicateIds.has(item.id) ? 0.6 : 1)
  }

  @Builder DatePreviewCard() {
    Column() {
      if (this.tempImportList.length === 0) {
        Column({ space: 10 }) {
          Text('📂').fontSize(40).margin({ top: 40 })
          Text('请选择微信账单或导出的Excel文件').fontColor(this.ColorSubText).fontSize(14)
          Text('温馨提示：目前只支持‘微信’和‘本应用’导出的Excel文件').fontColor(this.ColorSubText).fontSize(12)
        }.width('100%').justifyContent(FlexAlign.Center)
      } else {
        // 统计信息
        Row() {
          Text(`共 ${this.tempImportList.length} 条账单`)
            .fontSize(12)
            .fontColor(this.ColorSubText)
          Blank()
          if (this.duplicateIds.size > 0) {
            Text(`${this.duplicateIds.size} 条重复`)
              .fontSize(12)
              .fontColor('#FF6B6B')
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 8 })

        List({ space: 8 }) {
          ForEach(this.tempImportList, (item: BillItem, index: number) => {
            ListItem() {
              this.BillItemCell(item, index)
            }
          }, (item: BillItem, index: number) => `${item.id}_${index}`)
        }
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
        .padding({ bottom: 10 })
      }
    }
    .width('100%')
    .layoutWeight(1)
  }

  build() {
    Column() {
      Text(this.tempImportList.length > 0 ? '账单预览' : '数据导出与导入')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 25, bottom: 20 })

      this.DatePreviewCard()

      if (this.tempImportList.length > 0) {
        Row({ space: 15 }) {
          Button('重新选择')
            .layoutWeight(1)
            .height(45)
            .backgroundColor('#EEEEEE')
            .fontColor('#666666')
            .onClick(() => this.handlePreviewImport())

          Button('确认存入')
            .layoutWeight(1)
            .height(45)
            .backgroundColor(Color.Blue)
            .onClick(() => this.confirmSaveToDatabase())
        }
        .width('90%')
        .margin({ top: 20, bottom: 25 })
      } else {
        Row({ space: 15 }) {
          Button('导入账单文件')
            .layoutWeight(1)
            .height(50)
            .onClick(() => this.handlePreviewImport())

          Button('导出备份')
            .layoutWeight(1)
            .height(50)
            .backgroundColor(Color.Green)
            .onClick(() => this.handleExport())
        }
        .width('90%')
        .margin({ bottom: 35 })
      }
    }
    .width('100%')
    .height('80%')
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 20, topRight: 20 })
  }
}