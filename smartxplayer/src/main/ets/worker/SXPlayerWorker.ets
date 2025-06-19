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

import { ErrorEvent, MessageEvents, ThreadWorkerGlobalScope, worker } from '@kit.ArkTS';
import { PlayerWorkerRequest, PlayerWorkerResult, SXPlayerWorkerHandler } from './SXPlayerWorkerHandler';
import { SXAudioPlayer } from '../SXAudioPlayer';
import { LogUtil } from '../helper/LogUtil';
import { configLogTag, LogConfig } from '../SXWorkerPlayer';

/**
 * 子线程配置文件, 工作于子线程中
 * 注意!!!: worker中不要放置其他class, 否则编译失败.
 */
const workerPort: ThreadWorkerGlobalScope = worker.workerPort;

let handler: SXPlayerWorkerHandler
let enableLog: boolean = true
let logger: LogUtil = new LogUtil(enableLog, "SXPlayerWorker")

function setEnableLog(enable: boolean) {
  enableLog = enable
  logger = new LogUtil(enable, "SXPlayerWorker")
}

workerPort.onmessage = (event: MessageEvents) => {
  logger.debug(`worker handled param: ${JSON.stringify(event)}`)
  const data: PlayerWorkerRequest = event.data
  if (!data) {
    logger.error(`######## worker no param error: ${JSON.stringify(event)} !!! ########`)
    return
  }
  if (data.eventName == configLogTag) {
    setEnableLog((data.params[0] as LogConfig).enableLog)
    return
  }
  if (!handler) {
    handler = new SXPlayerWorkerHandler(new SXAudioPlayer(enableLog), enableLog, (result: PlayerWorkerResult) => {
      workerPort.postMessage(result)
    })
  }

  handler.handle(data)
}

workerPort.onmessageerror = (e: MessageEvents) => {
  logger.error(`######## worker error: ${JSON.stringify(e)} ########`)
}

workerPort.onerror = (e: ErrorEvent) => {
  logger.error(`######## worker error: ${JSON.stringify(e)} ########`)
}
