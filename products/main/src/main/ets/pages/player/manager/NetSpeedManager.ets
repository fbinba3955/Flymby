import { statistics } from "@kit.NetworkKit";
import { Logger } from "@ohos/common";
import { BusinessError } from "@kit.BasicServicesKit";
import StringUtil from "../../../utils/StringUtil";


/**
 * 网速管理器
 */
export class NetSpeedManager {

  isWatchSpeed: boolean = false;
  currentNetDxSpeed: string = '0KB/s'; // 网速

  // 网速变化了
  onNetSpeedChange: (value: string) => void = () => {};

  // 前一次的流量
  lastRxBytes: number = -1;

  // 开始监控网速
  async startWatchSpeed() {
    statistics.getAllRxBytes((error: BusinessError, stats: number) => {
      Logger.info("startWatchSpeed" + " - getUidRxBytes stats:" + stats + " error:" + error?.code)
      if (!error) {
        if (this.lastRxBytes >= 0) {
          this.currentNetDxSpeed = StringUtil.formatSpeed(stats - this.lastRxBytes)
          Logger.info("currentNetSpeed:" + this.currentNetDxSpeed)
          this.onNetSpeedChange(this.currentNetDxSpeed)
        }
        this.lastRxBytes = stats
      }
    })
    if (this.isWatchSpeed) {
      setTimeout(() => {
        this.startWatchSpeed()
      }, 1000)
    }
  }
}