import { common, Want } from "@kit.AbilityKit";
import { hilog } from "@kit.PerformanceAnalysisKit";
import { systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor } from "@kit.ArkData";
import { call, observer } from '@kit.TelephonyKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from "@kit.ArkUI";


/*
 通过DeepLink拉起应用市场指定的应用写评论页
 */
export function startAppGalleryDetailAbility(context: common.UIAbilityContext,  bundleName: string): void {
  let want: Want = {
    // 隐式指定action为ohos.want.action.appdetail
    action: 'ohos.want.action.appdetail',
    // bundleName为需要拉起写评论页的应用包名，action隐式指定为write-review，表示进入详情页后，下一步将拉起写评论页。
    uri: 'store://appgallery.huawei.com/app/detail?id=com.dano.DuarkBill_harmonys&action=write-review'
  };
  context.startAbility(want).then(() => {
    hilog.info(0x0001, '应用写评论页', `Succeeded in starting Ability successfully.`)
    promptAction.showToast({ message: '感谢您的支持！' })
  }).catch((error: BusinessError) => {
    hilog.error(0x0001, '应用写评论页', `Failed to startAbility. Code: ${error.code}, message is ${error.message}`);
  });
}



/**
 * 全局分享函数
 * @param uiContext 通过组件内 this.getUIContext() 获取
 * @param content 分享的正文内容
 * @param title 分享标题
 */
export async function doSystemShare(uiContext: UIContext, content: string, title: string) {
  // 1. 数据准备
  let shareData: systemShare.SharedData = new systemShare.SharedData({
    utd: uniformTypeDescriptor.UniformDataType.HYPERLINK,// 链接类型
    content: content,
    title: title,
    description: content,
  });

  // 2. 初始化控制器
  let controller: systemShare.ShareController = new systemShare.ShareController(shareData);

  try {
    // 3. 获取上下文
    const context = uiContext.getHostContext() as common.UIAbilityContext;

    // 4. 拉起面板
    await controller.show(context, {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DEFAULT,
    });

    console.info('分享成功');
  } catch (err) {
    console.error('分享出错', JSON.stringify(err));
  }
}


/**
 * 拨打电话功能函数
 * @param phoneNumber 电话号码字符串
 */
export function makePhoneCall(phoneNumber: string): void {
  // 1. 检查设备通话能力
  let isSupport = call.hasVoiceCapability();
  if (!isSupport) {
    console.error("当前设备不支持语音通话能力");
    return;
  }

  // 2. 跳转拨号界面
  call.makeCall(phoneNumber, (err: BusinessError) => {
    if (!err) {
      console.info(`成功拉起拨号界面: ${phoneNumber}`);
    } else {
      console.error(`拨号失败: ${JSON.stringify(err)}`);
    }
  });

  // 3. 订阅通话状态变化
  // 修正点：显式声明对象类型，或者直接传入符合要求的字面量
  // 这里的 slotId 必须是整数，且对象结构要符合规范
  observer.on("callStateChange", { slotId: 0 }, (data) => {
    // data 包含 state 和 number
    console.info(`通话状态变更: 状态码=${data.state}, 号码=${data.number}`);
  });
}


/**
 * 拉起系统邮件应用
 * @param context 建议传入 getContext(this) as common.UIAbilityContext
 * @param emailAddress 收件人邮箱（可选）
 */
export function startEmailApp(context: common.UIAbilityContext, emailAddress: string = ""): void {
  // 1. 构建 Want 参数
  // 建议使用隐式拉起，action 为 ohos.want.action.sendToData
  let want: Want = {
    action: 'ohos.want.action.sendToData',
    uri: emailAddress ? `mailto:${emailAddress}` : 'mailto:',
  };

  // 2. 执行拉起
  context.startAbility(want)
    .then(() => {
      console.info('成功拉起邮件应用');
    })
    .catch((err: BusinessError) => {
      console.error(`拉起邮件失败: Code: ${err.code}, message: ${err.message}`);
      // 这里可以根据需要增加一个 Toast 提示用户未找到邮件应用
    });
}