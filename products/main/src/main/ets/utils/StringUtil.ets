export default class StringUtil {
  constructor() {
  }

  static isNullStr: (value: string | null | undefined | Resource) => boolean = obj => {
    return typeof obj == 'undefined' || obj == null || obj === '';
  }

  // 时长数字(ms)转字符串
  static number2time(number: number) {

    if (!number || number < 0) {
      return '--:--'
    }

    const ms: number = number % 1000
    const totalSeconds = (number - ms) / 1000
    const s: number = totalSeconds % 60
    const totalMinutes = (totalSeconds - s) / 60
    const m: number = totalMinutes % 60
    const h: number = (totalMinutes - m) / 60

    if (h > 0) {
      return h.toString().padStart(2, '0') + ':' +
      m.toString().padStart(2, '0') + ':' +
      s.toString().padStart(2, '0')
    }

    return m.toString().padStart(2, '0') + ':' +
    s.toString().padStart(2, '0')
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

  // 计算影片文件大小
  static formatSize(size: number): string {
    if (size < 1024) {
      return size + 'B'
    } else if (size < 1024 * 1024) {
      return (size / 1024).toFixed(2) + 'KB'
    } else if (size < 1024 * 1024 * 1024) {
      return (size / 1024 / 1024).toFixed(2) + 'MB'
    } else {
      return (size / 1024 / 1024 / 1024).toFixed(2) + 'GB'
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

  static formatFileSize = (sizeInBytes: number): string => {
    if (sizeInBytes >= 1_073_741_824) { // 1 GB = 1024^3 bytes
      return (sizeInBytes / 1_073_741_824).toFixed(2) + 'G';
    } else if (sizeInBytes >= 1_048_576) { // 1 MB = 1024^2 bytes
      return (sizeInBytes / 1_048_576).toFixed(2) + 'M';
    } else if (sizeInBytes >= 1024) { // 1 KB = 1024^1 bytes
      return (sizeInBytes / 1024).toFixed(2) + 'k';
    } else {
      return sizeInBytes + 'B';
    }
  };
}