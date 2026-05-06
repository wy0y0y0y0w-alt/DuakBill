/**
 * 鸭梨记账 · 暖黄色治愈风视觉规范
 */

// --- 配色方案 ---
export const ColorMain: string = '#F6C344';      // 主色（鸭鸭黄）
export const ColorMainLight: string = '#FFD76A'; // 高亮黄（渐变用）
export const ColorMainBg: string = '#FFF3D6';    // 浅黄背景（卡片点缀）

export const ColorBg: string = '#F8F6F2';        // 全局背景（奶油白）
export const ColorCard: string = '#FFFFFF';      // 卡片白

export const ColorIncome: string = '#34C759';    // 收入（绿色）
export const ColorExpense: string = '#FF6B6B';   // 支出（柔红）

export const ColorText: string = '#333333';      // 主文字
export const ColorSubText: string = '#999999';   // 副文字
export const ColorBorder: string = '#F0F0F0';    // 分割线

// --- 扩展颜色 ---
export const ColorShadow: string = 'rgba(0,0,0,0.04)'; // 卡片阴影
export const ColorMask: string = 'rgba(0,0,0,0.3)';    // 蒙层

// --- 渐变（重点） ---
export const GradientMain: string[] = ['#FFD76A', '#F6C344']; // 主按钮渐变
export const GradientCard: string[] = ['#FFF3D6', '#FFE7A3']; // 卡片渐变

// --- 尺寸规范 ---
export const RadiusBig: number = 24;             // 大卡片（更圆润）
export const RadiusSmall: number = 14;           // 列表项
export const RadiusButton: number = 28;          // 按钮（更“鸭鸭”一点）

// --- 阴影 ---
export interface ShadowCardInfo {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

export const ShadowCard: ShadowCardInfo = {
  radius: 12,
  color: 'rgba(0,0,0,0.06)',
  offsetX: 0,
  offsetY: 4
}

// --- 动效配置 ---
export const ClickScale: ScaleOptions = { x: 0.96, y: 0.96 }; // 更Q一点
export const SpringCurve: Curve = Curve.EaseOut;
export const AnimDuration: number = 180;