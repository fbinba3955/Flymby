export default class StringUtil {
  constructor() {
  }

  static isNullStr: (value: string | null | undefined | Resource) => boolean = obj => {
    return typeof obj == 'undefined' || obj == null || obj === '';
  }
}