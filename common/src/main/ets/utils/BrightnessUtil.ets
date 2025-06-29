/**
 * 亮度管理工具类
 * @description: 管理页面亮度映射、缓存和窗口亮度控制
 * @author shijianting
 * @date 2024/12/16 20:00
 */
import { window } from "@kit.ArkUI";
import { BusinessError } from "@kit.BasicServicesKit";
import { LogUtil } from "@pura/harmony-utils";

interface GeneratedObjectLiteralInterface_1 {
  NAV_DESTINATION_DEFAULT: string;
  NAV_DESTINATION_VIDEO: string;
  SET_BRIGHTNESS_SLIDE: string;
  SET_BRIGHTNESS_CLICK: string;
  DEFAULT_BRIGHTNESS: number;
  MAX_BRIGHTNESS: number;
  MIN_BRIGHTNESS: number;
}

export class BrightnessUtil {
  // 默认亮度值
  private static readonly DEFAULT_BRIGHTNESS: number = -1;
  private static readonly MAX_BRIGHTNESS: number = 1.0;
  private static readonly MIN_BRIGHTNESS: number = 0.01;

  // 页面常量
  private static readonly NAV_DESTINATION_DEFAULT = 'default';
  private static readonly NAV_DESTINATION_VIDEO = 'video';

  // 设置亮度的来源标识
  private static readonly SET_BRIGHTNESS_SLIDE = 'slide';
  private static readonly SET_BRIGHTNESS_CLICK = 'click';

  // 维护页面与亮度的映射关系
  private static brightnessMap: Map<string, number> = new Map([
    [BrightnessUtil.NAV_DESTINATION_DEFAULT, BrightnessUtil.DEFAULT_BRIGHTNESS],
    [BrightnessUtil.NAV_DESTINATION_VIDEO, BrightnessUtil.DEFAULT_BRIGHTNESS]
  ]);

  private static currentWindow: window.Window | null = null;

  /**
   * 初始化窗口对象
   */
  public static async initWindow(context: Context): Promise<void> {
    try {
      BrightnessUtil.currentWindow = await window.getLastWindow(context);
      LogUtil.info('BrightnessUtil 窗口初始化成功');
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`BrightnessUtil 窗口初始化失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 获取当前窗口的亮度值
   * @returns
   */
  public static getCurrentWindowBright() {
    if (BrightnessUtil.currentWindow) {
      LogUtil.info(`BrightnessUtil 获取当前窗口亮度: ${BrightnessUtil.currentWindow.getWindowProperties().brightness}`);
      return BrightnessUtil.currentWindow.getWindowProperties().brightness
    } else {
      LogUtil.error('BrightnessUtil 当前窗口对象未初始化');
      return -1
    }
  }

  /**
   * 设置窗口亮度
   * @param brightness 亮度值 0.01-1.0
   * @param source 设置来源
   */
  public static async setBrightness(brightness: number | string, source: string): Promise<void> {
    try {
      let brightnessValue: number;

      if (typeof brightness === 'string') {
        // 如果传入的是页面名称，从映射中获取亮度
        brightnessValue = BrightnessUtil.brightnessMap.get(brightness) || BrightnessUtil.DEFAULT_BRIGHTNESS;
      } else {
        if (brightness < 0) { // -1为系统默认亮度
          brightnessValue = brightness
        } else {
          // 直接传入亮度值
          brightnessValue = Math.max(BrightnessUtil.MIN_BRIGHTNESS, Math.min(brightness, BrightnessUtil.MAX_BRIGHTNESS));
        }
      }

      if (BrightnessUtil.currentWindow) {
        await BrightnessUtil.currentWindow.setWindowBrightness(brightnessValue);
        LogUtil.info(`BrightnessUtil 设置亮度成功: ${brightnessValue}, 来源: ${source}`);
      } else {
        LogUtil.error('BrightnessUtil 窗口对象未初始化');
      }
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`BrightnessUtil 设置亮度失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 更新视频播放页亮度
   * @param brightness 亮度值
   */
  public static updateVideoBrightness(brightness: number): void {
    BrightnessUtil.setBrightness(brightness, BrightnessUtil.SET_BRIGHTNESS_SLIDE);
    BrightnessUtil.brightnessMap.set(BrightnessUtil.NAV_DESTINATION_VIDEO, brightness);
    LogUtil.info(`BrightnessUtil 更新视频页亮度缓存: ${brightness}`);
  }

  /**
   * 获取页面缓存的亮度值
   * @param pageName 页面名称
   */
  public static getPageBrightness(pageName: string): number {
    return BrightnessUtil.brightnessMap.get(pageName) || BrightnessUtil.DEFAULT_BRIGHTNESS;
  }

  /**
   * 设置页面亮度缓存
   * @param pageName 页面名称
   * @param brightness 亮度值
   */
  public static setPageBrightness(pageName: string, brightness: number): void {
    BrightnessUtil.brightnessMap.set(pageName, brightness);
    LogUtil.info(`BrightnessUtil 设置页面亮度缓存: ${pageName} = ${brightness}`);
  }

  /**
   * 进入视频页面，恢复视频页面亮度
   */
  public static async enterVideoPage(): Promise<void> {
    const videoBrightness = BrightnessUtil.getPageBrightness(BrightnessUtil.NAV_DESTINATION_VIDEO);
    await BrightnessUtil.setBrightness(videoBrightness, BrightnessUtil.SET_BRIGHTNESS_CLICK);
    LogUtil.info(`BrightnessUtil 进入视频页面，恢复亮度: ${videoBrightness}`);
  }

  /**
   * 退出视频页面，恢复默认亮度
   */
  public static async exitVideoPage(): Promise<void> {
    await BrightnessUtil.setBrightness(BrightnessUtil.NAV_DESTINATION_DEFAULT, BrightnessUtil.SET_BRIGHTNESS_CLICK);
    LogUtil.info('BrightnessUtil 退出视频页面，恢复默认亮度');
  }

  /**
   * 设置窗口保持屏幕常亮状态
   * @param keepScreenOn 是否保持屏幕常亮
   */
  public static async setWindowKeepScreenState(keepScreenOn: boolean): Promise<void> {
    try {
      if (BrightnessUtil.currentWindow) {
        await BrightnessUtil.currentWindow.setWindowKeepScreenOn(keepScreenOn);
        LogUtil.info(`BrightnessUtil 设置屏幕常亮状态: ${keepScreenOn}`);
      }
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`BrightnessUtil 设置屏幕常亮失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 获取常量
   */
  public static getConstants() {
    return ({
      NAV_DESTINATION_DEFAULT: BrightnessUtil.NAV_DESTINATION_DEFAULT,
      NAV_DESTINATION_VIDEO: BrightnessUtil.NAV_DESTINATION_VIDEO,
      SET_BRIGHTNESS_SLIDE: BrightnessUtil.SET_BRIGHTNESS_SLIDE,
      SET_BRIGHTNESS_CLICK: BrightnessUtil.SET_BRIGHTNESS_CLICK,
      DEFAULT_BRIGHTNESS: BrightnessUtil.DEFAULT_BRIGHTNESS,
      MAX_BRIGHTNESS: BrightnessUtil.MAX_BRIGHTNESS,
      MIN_BRIGHTNESS: BrightnessUtil.MIN_BRIGHTNESS
    } as GeneratedObjectLiteralInterface_1);
  }
}
