import { SubTitleData } from "../viewmodel/media/SubTitleData";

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

  // 解析字幕
  static parseSrt(srt: string): Array<SubTitleData> {
    const subtitles: Array<SubTitleData> = [];
    const blocks = srt.split(/\r?\n\r?\n/);

    blocks.forEach((block) => {
      let sub: SubTitleData = new SubTitleData();
      const lines = block.split(/\r?\n/);
      if (lines.length >= 3) {
        sub.id = parseInt(lines[0]);
        const times = lines[1].split(' --> ');
        sub.startTime = StringUtil.timeToMilliseconds(times[0]);
        sub.endTime = StringUtil.timeToMilliseconds(times[1]);
        sub.text = lines.slice(2).join('\n');
        subtitles.push(sub);
      }
    });

    return subtitles;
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

  static removeHtmlTags(str: string): string {
    // 移除所有 HTML 标签
    return str.replace(/<[^>]+>/g, '').replace(/<br\s*\/?>/g, '\n');  // 将 <br> 转换为换行符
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
}