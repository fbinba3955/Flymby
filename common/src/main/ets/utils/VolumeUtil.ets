/**
 * 音量管理工具类
 * @description: 管理系统音量控制
 * @author shijianting
 * @date 2024/12/16 21:00
 */
import { audio } from "@kit.AudioKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { LogUtil } from "@pura/harmony-utils";

/**
 * 音量常量接口
 */
interface VolumeConstants {
  DEFAULT_VOLUME: number;
  MAX_VOLUME: number;
  MIN_VOLUME: number;
  MAX_SYSTEM_VOLUME: number;
}

export class VolumeUtil {
  // 音量常量
  private static readonly DEFAULT_VOLUME: number = 0.5; // 默认音量 (0-1)
  private static readonly MAX_VOLUME: number = 1.0; // 最大音量
  private static readonly MIN_VOLUME: number = 0.0; // 最小音量
  private static readonly MAX_SYSTEM_VOLUME: number = 15; // 系统最大音量值

  private static audioManager: audio.AudioManager | null = null;
  private static audioVolumeManager: audio.AudioVolumeManager | null = null;
  private static audioVolumeGroupManager: audio.AudioVolumeGroupManager | null = null;

  /**
   * 初始化音量管理器
   */
  public static async initVolumeManager(): Promise<void> {
    try {
      // 获取音频管理器
      VolumeUtil.audioManager = audio.getAudioManager();
      // 获取音量管理器
      VolumeUtil.audioVolumeManager = VolumeUtil.audioManager.getVolumeManager();
      // 获取音量组管理器
      VolumeUtil.audioVolumeGroupManager = VolumeUtil.audioVolumeManager.getVolumeGroupManagerSync(audio.DEFAULT_VOLUME_GROUP_ID);
      LogUtil.info('VolumeUtil 音量管理器初始化成功');
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 音量管理器初始化失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 设置媒体音量
   * @param volume 音量值 0.0-1.0
   */
  public static async setMediaVolume(volume: number): Promise<void> {
    try {
      if (!VolumeUtil.audioManager) {
        LogUtil.error('VolumeUtil 音频管理器未初始化');
        return;
      }

      // 将0-1的音量值转换为系统音量值0-15
      const systemVolume = Math.round(volume * VolumeUtil.MAX_SYSTEM_VOLUME);
      const validVolume = Math.max(0, Math.min(systemVolume, VolumeUtil.MAX_SYSTEM_VOLUME));

      // 使用音频管理器设置音量
      await VolumeUtil.audioManager.setVolume(audio.AudioVolumeType.MEDIA, validVolume);
      LogUtil.info(`VolumeUtil 设置媒体音量成功: ${validVolume} (${volume})`);
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 设置媒体音量失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 获取当前媒体音量
   * @returns 音量值 0.0-1.0
   */
  public static async getMediaVolume(): Promise<number> {
    try {
      if (!VolumeUtil.audioVolumeGroupManager) {
        LogUtil.error('VolumeUtil 音量组管理器未初始化');
        return VolumeUtil.DEFAULT_VOLUME;
      }

      // 使用音量组管理器的同步方法获取音量
      const systemVolume = VolumeUtil.audioVolumeGroupManager.getVolumeSync(audio.AudioVolumeType.MEDIA);
      // 将系统音量值0-15转换为0-1的音量值
      const normalizedVolume = systemVolume / VolumeUtil.MAX_SYSTEM_VOLUME;
      LogUtil.info(`VolumeUtil 获取当前媒体音量: ${systemVolume} (${normalizedVolume})`);
      return normalizedVolume;
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 获取媒体音量失败: ${error.code}, ${error.message}`);
      return VolumeUtil.DEFAULT_VOLUME;
    }
  }

  /**
   * 获取最大音量值
   * @returns 最大音量值 0.0-1.0
   */
  public static async getMaxVolume(): Promise<number> {
    try {
      if (!VolumeUtil.audioVolumeGroupManager) {
        LogUtil.error('VolumeUtil 音量组管理器未初始化');
        return VolumeUtil.MAX_VOLUME;
      }

      // 使用音量组管理器获取最大音量
      const maxSystemVolume = await VolumeUtil.audioVolumeGroupManager.getMaxVolume(audio.AudioVolumeType.MEDIA);
      const normalizedMaxVolume = maxSystemVolume / VolumeUtil.MAX_SYSTEM_VOLUME;
      LogUtil.info(`VolumeUtil 获取最大音量: ${maxSystemVolume} (${normalizedMaxVolume})`);
      return normalizedMaxVolume;
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 获取最大音量失败: ${error.code}, ${error.message}`);
      return VolumeUtil.MAX_VOLUME;
    }
  }

  /**
   * 获取最小音量值
   * @returns 最小音量值 0.0-1.0
   */
  public static async getMinVolume(): Promise<number> {
    try {
      if (!VolumeUtil.audioVolumeGroupManager) {
        LogUtil.error('VolumeUtil 音量组管理器未初始化');
        return VolumeUtil.MIN_VOLUME;
      }

      // 使用音量组管理器获取最小音量
      const minSystemVolume = await VolumeUtil.audioVolumeGroupManager.getMinVolume(audio.AudioVolumeType.MEDIA);
      const normalizedMinVolume = minSystemVolume / VolumeUtil.MAX_SYSTEM_VOLUME;
      LogUtil.info(`VolumeUtil 获取最小音量: ${minSystemVolume} (${normalizedMinVolume})`);
      return normalizedMinVolume;
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 获取最小音量失败: ${error.code}, ${error.message}`);
      return VolumeUtil.MIN_VOLUME;
    }
  }

  /**
   * 判断是否静音
   * @returns 是否静音
   */
  public static async isMuted(): Promise<boolean> {
    try {
      if (!VolumeUtil.audioVolumeGroupManager) {
        LogUtil.error('VolumeUtil 音量组管理器未初始化');
        return false;
      }

      // 使用音量组管理器同步方法检查是否静音
      const isMuted = VolumeUtil.audioVolumeGroupManager.isMuteSync(audio.AudioVolumeType.MEDIA);
      LogUtil.info(`VolumeUtil 获取静音状态: ${isMuted}`);
      return isMuted;
    } catch (err) {
      LogUtil.error(`VolumeUtil 判断静音状态失败: ${err}`);
      return false;
    }
  }

  /**
   * 设置静音
   * @param mute 是否静音
   */
  public static async setMute(mute: boolean): Promise<void> {
    try {
      if (!VolumeUtil.audioManager) {
        LogUtil.error('VolumeUtil 音频管理器未初始化');
        return;
      }

      // 使用音频管理器设置静音
      await VolumeUtil.audioManager.mute(audio.AudioVolumeType.MEDIA, mute);
      LogUtil.info(`VolumeUtil 设置静音状态: ${mute}`);
    } catch (err) {
      const error = err as BusinessError;
      LogUtil.error(`VolumeUtil 设置静音失败: ${error.code}, ${error.message}`);
    }
  }

  /**
   * 增加音量
   * @param step 增加的步长 (0-1)
   */
  public static async increaseVolume(step: number = 0.1): Promise<void> {
    try {
      const currentVolume = await VolumeUtil.getMediaVolume();
      const newVolume = Math.min(currentVolume + step, VolumeUtil.MAX_VOLUME);
      await VolumeUtil.setMediaVolume(newVolume);
      LogUtil.info(`VolumeUtil 增加音量: ${currentVolume} -> ${newVolume}`);
    } catch (err) {
      LogUtil.error(`VolumeUtil 增加音量失败: ${err}`);
    }
  }

  /**
   * 减少音量
   * @param step 减少的步长 (0-1)
   */
  public static async decreaseVolume(step: number = 0.1): Promise<void> {
    try {
      const currentVolume = await VolumeUtil.getMediaVolume();
      const newVolume = Math.max(currentVolume - step, VolumeUtil.MIN_VOLUME);
      await VolumeUtil.setMediaVolume(newVolume);
      LogUtil.info(`VolumeUtil 减少音量: ${currentVolume} -> ${newVolume}`);
    } catch (err) {
      LogUtil.error(`VolumeUtil 减少音量失败: ${err}`);
    }
  }

  /**
   * 重置音量到默认值
   */
  public static async resetVolume(): Promise<void> {
    try {
      await VolumeUtil.setMediaVolume(VolumeUtil.DEFAULT_VOLUME);
      LogUtil.info(`VolumeUtil 重置音量到默认值: ${VolumeUtil.DEFAULT_VOLUME}`);
    } catch (err) {
      LogUtil.error(`VolumeUtil 重置音量失败: ${err}`);
    }
  }

  /**
   * 获取常量
   */
  public static getConstants(): VolumeConstants {
    return {
      DEFAULT_VOLUME: VolumeUtil.DEFAULT_VOLUME,
      MAX_VOLUME: VolumeUtil.MAX_VOLUME,
      MIN_VOLUME: VolumeUtil.MIN_VOLUME,
      MAX_SYSTEM_VOLUME: VolumeUtil.MAX_SYSTEM_VOLUME
    };
  }
}
