/**
 * 字符串工具类
 * @description: 提供字符串相关的工具方法
 * @author: 系统自动生成
 * @date: 2024/12/16
 */

export class StringUtil {
  constructor() {
  }

  static isNullStr: (value: string | null | undefined | Resource) => boolean = obj => {
    return typeof obj == 'undefined' || obj == null || obj === '';
  }

  /**
   * 将毫秒数转换为时间格式字符串
   * @param milliseconds 毫秒数
   * @returns 格式化的时间字符串 (HH:MM:SS 或 MM:SS)
   */
  static number2time(milliseconds: number): string {
    if (!milliseconds || milliseconds < 0) {
      return '00:00';
    }

    const totalSeconds = Math.floor(milliseconds / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    if (hours > 0) {
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    }
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }

  static formatDate(date?: Date): string {
    if (!date) {
      return ""
    }
    // 获取年份
    const year: number = date.getFullYear();

    // 获取月份，并将月份加1，因为getMonth()返回的月份是从0开始的
    let month: number | string = date.getMonth() + 1;

    // 获取日期
    let day: number | string = date.getDate();

    // 如果月份或日期小于10，前面补0
    month = month < 10 ? '0' + month : month;
    day = day < 10 ? '0' + day : day;

    // 拼接成你需要的格式
    return `${year}-${month}-${day}`;
  }

  static formatISODateToYYYY_MM_DD(isoDate?: string): string {
    if (!isoDate) {
      return "----:--:--"
    }
    // 创建 Date 对象
    const date = new Date(isoDate);

    // 获取年份
    const year: number = date.getFullYear();

    // 获取月份，并将月份加1，因为getMonth()返回的月份是从0开始的
    let month: number | string = date.getMonth() + 1;

    // 获取日期
    let day: number | string = date.getDate();

    // 如果月份或日期小于10，前面补0
    month = month < 10 ? '0' + month : month;
    day = day < 10 ? '0' + day : day;

    // 拼接成你需要的格式
    return `${year}-${month}-${day}`;
  }

  static getYearFromISODate(isoDate?: string): string {
    if (!isoDate) {
      return ""
    }
    // 将字符串解析为Date对象
    const date = new Date(isoDate)

    // 使用getFullYear()方法获取年份
    const year = date.getFullYear()

    return year + ""
  }

  /**
   * 格式化文件大小
   * @param bytes 字节数
   * @returns 格式化的文件大小字符串
   */
  static formatFileSize(bytes: number): string {
    if (bytes === 0) return '0 B';

    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));

    return `${parseFloat((bytes / Math.pow(k, i)).toFixed(2))} ${sizes[i]}`;
  }

  // 格式化网速
  static formatSpeed(speed: number): string {
    if (speed < 1024) {
      return speed + 'B/s'
    } else if (speed < 1024 * 1024) {
      return (speed / 1024).toFixed(2) + 'KB/s'
    } else if (speed < 1024 * 1024 * 1024) {
      return (speed / 1024 / 1024).toFixed(2) + 'MB/s'
    } else {
      return (speed / 1024 / 1024 / 1024).toFixed(2) + 'GB/s'
    }
  }

  // 计算影片时长，展示为几天几小时几分几秒
  static formatTime(time: number): string {
    // 将RunTimeTicks转换为秒
    let second = time / 10000000;

    // 计算天数
    const days = Math.floor(second / (60 * 60 * 24));
    second %= 60 * 60 * 24;

    // 计算小时数
    const hours = Math.floor(second / (60 * 60));
    second %= 60 * 60;

    // 计算分钟数
    const minutes = Math.floor(second / 60);

    // 剩余的秒数
    const seconds = Math.floor(second % 60);

    // 格式化输出
    let result = '';
    if (days > 0) {
      result += days + '天';
    }
    if (hours > 0) {
      result += hours + '小时';
    }
    if (minutes > 0) {
      result += minutes + '分钟';
    }
    if (seconds > 0 || result === '') { // 如果没有天、小时、分钟，就显示秒
      result += seconds + '秒';
    }

    return result;
  }

  // ms转化为ticks
  static ms2Ticks(timeMs: number): number {
    return timeMs * 10000;
  }

  // 00:00:45,375 -> ms
  static timeToMilliseconds(time: string): number {
    // 使用正则表达式匹配小时、分钟、秒和毫秒
    const regex = /(\d{2}):(\d{2}):(\d{2}),(\d{3})/;
    const matches = time.match(regex);

    if (!matches) {
      throw new Error('Invalid time format');
    }

    // 提取小时、分钟、秒和毫秒
    const hours = parseInt(matches[1]);
    const minutes = parseInt(matches[2]);
    const seconds = parseInt(matches[3]);
    const milliseconds = parseInt(matches[4]);

    // 计算总毫秒数
    return (hours * 3600 + minutes * 60 + seconds) * 1000 + milliseconds;
  }

  /**
   * 移除HTML标签
   * @param htmlString HTML字符串
   * @returns 移除HTML标签后的纯文本
   */
  static removeHtmlTags(htmlString: string): string {
    if (!htmlString) return '';
    return htmlString.replace(/<[^>]*>/g, '');
  }

  // 截取字符串的前几位和后几位，中间用省略号代替
  static splitText(originText: string, startCharLong: number, endCharLong: number): string {
    // 如果title超过10个字符，截取前5个后5个，中间有…替代，返回string格式数据
    if (originText.length > startCharLong + endCharLong) {
      return originText.slice(0, startCharLong) + '…' + originText.slice(-endCharLong)
    } else {
      return originText
    }
  }

  /**
   * 判断字符串是否为空
   * @param str 字符串
   * @returns 是否为空
   */
  static isEmpty(str: string | undefined | null): boolean {
    return !str || str.trim().length === 0;
  }

  /**
   * 截断字符串
   * @param str 原字符串
   * @param maxLength 最大长度
   * @param suffix 后缀，默认为'...'
   * @returns 截断后的字符串
   */
  static truncate(str: string, maxLength: number, suffix: string = '...'): string {
    if (!str || str.length <= maxLength) {
      return str;
    }
    return str.substring(0, maxLength - suffix.length) + suffix;
  }
}
