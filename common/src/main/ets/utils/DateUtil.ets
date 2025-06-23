/**
 * 日期时间工具类
 * @description: 提供日期时间相关的工具方法
 * @author: 系统自动生成
 * @date: 2024/12/16
 */

export class DateUtil {
  
  /**
   * 获取当前时间的格式化字符串
   * @param format 格式字符串，如 "HH:mm", "yyyy-MM-dd HH:mm:ss"
   * @returns 格式化的时间字符串
   */
  static getTodayStr(format: string): string {
    const now = new Date();
    
    switch (format) {
      case 'HH:mm':
        return `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`;
      case 'HH:mm:ss':
        return `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}`;
      case 'yyyy-MM-dd':
        return `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`;
      case 'yyyy-MM-dd HH:mm:ss':
        return `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')} ${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}:${now.getSeconds().toString().padStart(2, '0')}`;
      case 'MM-dd HH:mm':
        return `${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')} ${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`;
      default:
        return now.toISOString();
    }
  }
  
  /**
   * 获取当前时间戳
   * @returns 时间戳（毫秒）
   */
  static getCurrentTimestamp(): number {
    return Date.now();
  }
  
  /**
   * 格式化时间戳
   * @param timestamp 时间戳（毫秒）
   * @param format 格式字符串
   * @returns 格式化的时间字符串
   */
  static formatTimestamp(timestamp: number, format: string): string {
    const date = new Date(timestamp);
    
    switch (format) {
      case 'HH:mm':
        return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
      case 'HH:mm:ss':
        return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}:${date.getSeconds().toString().padStart(2, '0')}`;
      case 'yyyy-MM-dd':
        return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
      case 'yyyy-MM-dd HH:mm:ss':
        return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')} ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}:${date.getSeconds().toString().padStart(2, '0')}`;
      default:
        return date.toISOString();
    }
  }
  
  /**
   * 获取时间差的可读字符串
   * @param startTime 开始时间戳
   * @param endTime 结束时间戳，默认为当前时间
   * @returns 时间差字符串，如 "2分钟前"、"1小时前"
   */
  static getTimeDifferenceString(startTime: number, endTime: number = Date.now()): string {
    const diff = endTime - startTime;
    const seconds = Math.floor(diff / 1000);
    const minutes = Math.floor(seconds / 60);
    const hours = Math.floor(minutes / 60);
    const days = Math.floor(hours / 24);
    
    if (days > 0) {
      return `${days}天前`;
    } else if (hours > 0) {
      return `${hours}小时前`;
    } else if (minutes > 0) {
      return `${minutes}分钟前`;
    } else {
      return '刚刚';
    }
  }
  
  /**
   * 判断是否为今天
   * @param timestamp 时间戳
   * @returns 是否为今天
   */
  static isToday(timestamp: number): boolean {
    const today = new Date();
    const targetDate = new Date(timestamp);
    
    return today.getFullYear() === targetDate.getFullYear() &&
           today.getMonth() === targetDate.getMonth() &&
           today.getDate() === targetDate.getDate();
  }
  
  /**
   * 判断是否为昨天
   * @param timestamp 时间戳
   * @returns 是否为昨天
   */
  static isYesterday(timestamp: number): boolean {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    const targetDate = new Date(timestamp);
    
    return yesterday.getFullYear() === targetDate.getFullYear() &&
           yesterday.getMonth() === targetDate.getMonth() &&
           yesterday.getDate() === targetDate.getDate();
  }
} 