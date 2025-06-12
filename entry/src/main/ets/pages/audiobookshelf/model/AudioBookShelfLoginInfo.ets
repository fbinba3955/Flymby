export class AudioBookShelfLoginInfo {

  token?: string;

  remark?: string;

  baseUrl: string;

  /**
   * User name.
   */
  userName: string;

  /**
   * Password.
   */
  password: string;

  constructor(userName: string, password: string, baseUrl: string) {
    this.userName = userName;
    this.password = password;
    this.baseUrl = baseUrl;
  }
}