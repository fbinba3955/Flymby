/*
 * Copyright (c) 2025 Shanghai Microphone Culture Media Co., Ltd. All rights reserved.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { hilog } from '@kit.PerformanceAnalysisKit';

const MAIN_TAG = "sxplayer"
const DOMAIN = 0x0000

export class LogUtil {
  private tag: string
  private enable: boolean

  constructor(enable: boolean, tag: string) {
    this.enable = enable
    this.tag = tag
  }

  private isEnabled(level: hilog.LogLevel) {
    return this.enable && hilog.isLoggable(DOMAIN, MAIN_TAG, level)
  }

  debug(msg: string) {
    if (this.isEnabled(hilog.LogLevel.INFO)) {
      hilog.debug(DOMAIN, MAIN_TAG, `[${this.tag}] ${msg}`)
    }
  }

  info(msg: string) {
    if (this.isEnabled(hilog.LogLevel.INFO)) {
      hilog.info(DOMAIN, MAIN_TAG, `[${this.tag}] ${msg}`)
    }
  }

  warn(msg: string) {
    if (this.isEnabled(hilog.LogLevel.WARN)) {
      hilog.warn(DOMAIN, MAIN_TAG, `[${this.tag}] ${msg}`)
    }
  }

  error(msg: string) {
    if (this.isEnabled(hilog.LogLevel.ERROR)) {
      hilog.error(DOMAIN, MAIN_TAG, `[${this.tag}] ${msg}`)
    }
  }

  fatal(msg: string) {
    if (this.isEnabled(hilog.LogLevel.FATAL)) {
      hilog.fatal(DOMAIN, MAIN_TAG, `[${this.tag}] ${msg}`)
    }
  }
}