/**
 * 日期工具类
 * 统一处理月份、日期格式化、日期计算等
 */
export class DateUtils {

  /**
   * 获取当前月份 (格式: YYYY-MM)
   */
  public static getCurrentMonth(): string {
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: string = (now.getMonth() + 1).toString().padStart(2, '0');
    return `${year}-${month}`;
  }

  /**
   * 获取当前日期 (格式: YYYY-MM-DD)
   */
  public static getCurrentDate(): string {
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: string = (now.getMonth() + 1).toString().padStart(2, '0');
    const day: string = now.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 获取当前年份
   */
  public static getCurrentYear(): number {
    return new Date().getFullYear();
  }

  /**
   * 获取当前月份数字 (1-12)
   */
  public static getCurrentMonthNumber(): number {
    return new Date().getMonth() + 1;
  }

  /**
   * 格式化日期显示 (YYYY年MM月)
   */
  public static formatYearMonth(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    if (parts.length < 2) {
      return dateStr;
    }
    return parts[0] + '年' + parts[1] + '月';
  }

  /**
   * 格式化日期显示 (MM月DD日)
   */
  public static formatMonthDay(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    if (parts.length < 3) {
      return dateStr;
    }
    return parts[1] + '月' + parts[2] + '日';
  }

  /**
   * 格式化日期显示 (完整: YYYY年MM月DD日)
   */
  public static formatFullDate(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    if (parts.length < 3) {
      return dateStr;
    }
    return parts[0] + '年' + parts[1] + '月' + parts[2] + '日';
  }

  /**
   * 标准化日期格式 (将 2026-5-1 转为 2026-05-01)
   */
  public static normalizeDate(dateStr: string): string {
    const parts: string[] = dateStr.split('-');
    if (parts.length === 3) {
      const year: string = parts[0];
      const month: string = parts[1].padStart(2, '0');
      const day: string = parts[2].padStart(2, '0');
      return `${year}-${month}-${day}`;
    }
    return dateStr;
  }

  /**
   * 获取月份的前缀 (用于日期比较，返回 YYYY-MM)
   */
  public static getMonthPrefix(dateStr: string): string {
    const normalized: string = DateUtils.normalizeDate(dateStr);
    return normalized.substring(0, 7);
  }

  /**
   * 判断日期是否属于指定月份
   */
  public static isDateInMonth(dateStr: string, monthStr: string): boolean {
    return DateUtils.getMonthPrefix(dateStr) === monthStr;
  }

  /**
   * 比较两个月份的大小
   * @returns 1: month1 > month2, -1: month1 < month2, 0: 相等
   */
  public static compareMonth(month1: string, month2: string): number {
    if (month1 === month2) {
      return 0;
    }
    return month1 > month2 ? 1 : -1;
  }

  /**
   * 判断月份是否超过当前月份
   */
  public static isFutureMonth(monthStr: string): boolean {
    return DateUtils.compareMonth(monthStr, DateUtils.getCurrentMonth()) > 0;
  }

  /**
   * 切换月份
   * @param currentMonth 当前月份 (YYYY-MM)
   * @param step 步长 (+1 下月, -1 上月)
   * @returns 新的月份
   */
  public static changeMonth(currentMonth: string, step: number): string {
    const parts: string[] = currentMonth.split('-');
    let year: number = parseInt(parts[0]);
    let month: number = parseInt(parts[1]);
    let newMonth: number = month + step;
    let newYear: number = year;

    if (newMonth < 1) {
      newYear = year - 1;
      newMonth = 12;
    } else if (newMonth > 12) {
      newYear = year + 1;
      newMonth = 1;
    }

    const monthStr: string = newMonth.toString().padStart(2, '0');
    return `${newYear}-${monthStr}`;
  }

  /**
   * 切换月份（带边界检查，不能超过当前月）
   * @param currentMonth 当前月份
   * @param step 步长 (+1 下月, -1 上月)
   * @returns 新的月份，如果超出限制则返回原月份
   */
  public static changeMonthWithLimit(currentMonth: string, step: number): string {
    const newMonth: string = DateUtils.changeMonth(currentMonth, step);
    if (step > 0 && DateUtils.isFutureMonth(newMonth)) {
      return currentMonth;
    }
    return newMonth;
  }

  /**
   * 获取月份的天数
   */
  public static getDaysInMonth(monthStr: string): number {
    const parts: string[] = monthStr.split('-');
    const year: number = parseInt(parts[0]);
    const month: number = parseInt(parts[1]);
    return new Date(year, month, 0).getDate();
  }

  /**
   * 获取月份第一天是星期几 (周一为0，周日为6)
   */
  public static getFirstDayOffset(monthStr: string): number {
    const parts: string[] = monthStr.split('-');
    const year: number = parseInt(parts[0]);
    const month: number = parseInt(parts[1]);
    const firstDay: number = new Date(year, month - 1, 1).getDay();
    return firstDay === 0 ? 6 : firstDay - 1;
  }

  /**
   * 获取最近7天的日期（从今天往前推）
   * @returns 日期数组，从7天前到今天
   */
  public static getLast7Days(): string[] {
    const dates: string[] = [];
    for (let i: number = 6; i >= 0; i--) {
      const d: Date = new Date();
      d.setDate(d.getDate() - i);
      const year: number = d.getFullYear();
      const month: string = (d.getMonth() + 1).toString().padStart(2, '0');
      const day: string = d.getDate().toString().padStart(2, '0');
      dates.push(`${year}-${month}-${day}`);
    }
    return dates;
  }

  /**
   * 获取月份的最后几天（用于趋势图）
   * @param monthStr 月份 (YYYY-MM)
   * @param days 天数，默认7天
   * @returns 日期数组
   */
  public static getLastDaysOfMonth(monthStr: string, days: number = 7): string[] {
    const daysInMonth: number = DateUtils.getDaysInMonth(monthStr);
    const startDay: number = Math.max(1, daysInMonth - days + 1);
    const dates: string[] = [];

    const parts: string[] = monthStr.split('-');
    const year: number = parseInt(parts[0]);
    const month: number = parseInt(parts[1]);
    const monthPad: string = month.toString().padStart(2, '0');

    for (let day: number = startDay; day <= daysInMonth; day++) {
      dates.push(`${year}-${monthPad}-${day.toString().padStart(2, '0')}`);
    }
    return dates;
  }

  /**
   * 获取趋势图显示的日期标签（用于横坐标）
   * @param monthStr 月份
   * @param isCurrentMonth 是否是当前月
   * @returns 标签数组，如 ['25日', '26日', ...]
   */
  public static getTrendLabels(monthStr: string, isCurrentMonth: boolean): string[] {
    const labels: string[] = [];
    if (isCurrentMonth) {
      const dates: string[] = DateUtils.getLast7Days();
      for (let i: number = 0; i < dates.length; i++) {
        const day: number = parseInt(dates[i].split('-')[2]);
        labels.push(day.toString() + '日');
      }
    } else {
      const dates: string[] = DateUtils.getLastDaysOfMonth(monthStr);
      for (let i: number = 0; i < dates.length; i++) {
        const day: number = parseInt(dates[i].split('-')[2]);
        labels.push(day.toString() + '日');
      }
    }
    return labels;
  }

  /**
   * 获取趋势图对应的完整日期（用于匹配账单）
   * @param monthStr 月份
   * @param isCurrentMonth 是否是当前月
   * @returns 日期数组 (YYYY-MM-DD)
   */
  public static getTrendDates(monthStr: string, isCurrentMonth: boolean): string[] {
    if (isCurrentMonth) {
      return DateUtils.getLast7Days();
    } else {
      return DateUtils.getLastDaysOfMonth(monthStr);
    }
  }

  /**
   * 判断是否同一天
   */
  public static isSameDay(date1: string, date2: string): boolean {
    return DateUtils.normalizeDate(date1) === DateUtils.normalizeDate(date2);
  }

  /**
   * 获取年份列表（从最早账单年份到现在）
   */
  public static getYearRange(minYear?: number): string[] {
    const currentYear: number = DateUtils.getCurrentYear();
    const startYear: number = minYear !== undefined ? minYear : currentYear - 2;
    const years: string[] = [];
    for (let year: number = startYear; year <= currentYear; year++) {
      years.push(year.toString());
    }
    return years;
  }
}