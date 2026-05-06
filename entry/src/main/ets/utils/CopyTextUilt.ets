import { pasteboard } from "@kit.BasicServicesKit";
import { promptAction } from "@kit.ArkUI";

class CopyTextUilt {
  /*
   * 复制文本到系统剪贴板
   * @param text - 要复制的文本
   * @returns void
   */
  copyText(text: string) {
    // 从全局状态获取UI上下文（用于显示提示）
    const uiContext: UIContext | undefined = AppStorage.get('context');

    // 创建剪贴板内容对象（指定为纯文本类型）
    const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);

    // 获取系统剪贴板实例
    const systemPasteboard = pasteboard.getSystemPasteboard();

    // 将文本存入剪贴板
    systemPasteboard.setData(pasteboardData);

    // 读取剪贴板内容进行验证
    systemPasteboard.getData().then((data) => {
      if (data) {
        // 复制成功，显示提示框s
        promptAction.showToast({ message: '复制成功', duration: 2000 })
      } else {
        // 复制失败，显示提示框
        promptAction.showToast({ message: '复制失败', duration: 2000 })
      }
    })
  }
}
const copyUtil = new CopyTextUilt()
export default copyUtil