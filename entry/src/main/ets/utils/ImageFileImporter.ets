import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

class ImageFileImporter {
  private context: common.UIAbilityContext = getContext() as common.UIAbilityContext

  /**
   * 从相册选择图片并保存到应用沙箱
   */
  async importImages(maxSelectNumber: number = 1): Promise<string[]> {
    try {
      console.info('【图片导入】步骤1：启动相册选择器');
      const selectedUris = await this.selectImagesFromAlbum(maxSelectNumber);

      if (selectedUris.length === 0) {
        console.info('【图片导入】用户取消选择');
        return [];
      }

      console.info(`【图片导入】步骤2：已获取到 ${selectedUris.length} 个原始URI`);

      const savedPaths: string[] = [];
      // 使用 for...of 确保严格的异步顺序执行
      for (const uri of selectedUris) {
        try {
          console.info(`【图片导入】正在处理: ${uri}`);
          const savedPath = await this.saveImageFile(uri, savedPaths.length);
          savedPaths.push(savedPath);
        } catch (fileError) {
          console.error(`【图片导入】单个文件保存失败: ${JSON.stringify(fileError)}`);
        }
      }

      return savedPaths;
    } catch (error) {
      console.error('【图片导入】主进程异常:', JSON.stringify(error));
      return [];
    }
  }

  /**
   * 唤起系统相册
   */
  private async selectImagesFromAlbum(maxSelectNumber: number): Promise<string[]> {
    const photoPicker = new picker.PhotoViewPicker();
    const options = new picker.PhotoSelectOptions();
    options.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
    options.maxSelectNumber = maxSelectNumber;

    const result = await photoPicker.select(options);
    return result.photoUris;
  }

  /**
   * 核心保存逻辑
   */
  private async saveImageFile(sourceUri: string, index: number): Promise<string> {
    const saveDir = `${this.context.filesDir}/avatars`; // 专门存放头像的目录
    await this.ensureDirectoryExists(saveDir);

    // 统一生成 jpg 后缀，避免 URI 中无扩展名导致的问题
    const fileName = `avatar_${Date.now()}_${index}.jpg`;
    const targetPath = `${saveDir}/${fileName}`;

    await this.copyFile(sourceUri, targetPath);
    return targetPath;
  }

  /**
   * 确保目录存在[cite: 1]
   */
  private async ensureDirectoryExists(dirPath: string): Promise<void> {
    try {
      await fs.mkdir(dirPath, true);
    } catch (err) {
      const error = err as BusinessError;
    }
  }

  /**
   * 使用系统级 copyFile 提高稳定性[cite: 1]
   */
  private async copyFile(sourceUri: string, targetPath: string): Promise<void> {
    let srcFile: fs.File | null = null;
    let dstFile: fs.File | null = null;

    try {
      // 必须使用 READ_ONLY 模式打开 DataShare URI[cite: 1]
      srcFile = await fs.open(sourceUri, fs.OpenMode.READ_ONLY);
      dstFile = await fs.open(targetPath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);

      // 直接拷贝文件描述符的内容[cite: 1]
      await fs.copyFile(srcFile.fd, dstFile.fd);
      console.info(`【图片导入】文件已成功写入沙箱: ${targetPath}`);
    } catch (err) {
      console.error(`【图片导入】文件IO错误: ${JSON.stringify(err)}`);
    } finally {
      if (srcFile) await fs.close(srcFile.fd);
      if (dstFile) await fs.close(dstFile.fd);
    }
  }
}

export const imageFileImporter = new ImageFileImporter();