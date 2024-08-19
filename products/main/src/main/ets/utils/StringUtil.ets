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
}