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
}