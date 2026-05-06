import cryptoFramework from '@ohos.security.cryptoFramework';
import util from '@ohos.util';
import { BusinessError } from '@kit.BasicServicesKit';

export async function md5Hash(text: string): Promise<string> {
  try {
    const md = cryptoFramework.createMd('MD5');
    const encoder = new util.TextEncoder();
    const data = encoder.encodeInto(text);
    md.updateSync({ data });
    const result = md.digestSync();
    const hexArray = Array.from(new Uint8Array(result.data));
    const hexString = hexArray.map(b => b.toString(16).padStart(2, '0')).join('');
    return hexString;
  } catch (err) {
    const error = err as BusinessError;
    console.error('MD5加密错误：', JSON.stringify(error));
    return '';
  }
}