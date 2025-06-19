## SmartXPlayer

## 一. 简介

[SmartXPlayer](https://gitee.com/qingtingfm/smartx-player.git)
是一个对[AVPlayer](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/using-avplayer-for-playback)进行二次封装的库,
支持本地音频和网络音频播放. 并进行了多线程改造, 播放器最终实现在子线程中进行, 性能全面提升.
另外还对AVSession进行处理. 并支持投播功能.

## 二. 下载安装

```
ohpm install @qtfm/smartxplayer
```

OpenHarmony ohpm
环境配置等更多内容, 请参考[如何安装 OpenHarmony ohpm 包](https://ohpm.openharmony.cn/#/cn/help/downloadandinstall)

## 三. 支持功能

1. 支持子线程播放, 播放器最终实现在子线程, 性能全面提升.
2. 支持后台长时任务, 自动申请/释放长时任务, 体验提升.
3. 支持AVSession, 支持通知栏播放器控制.
4. 支持投播功能, 无需任何配置, SmartXPlayer内部支持无缝投播功能.
5. 支持音频焦点抢断. 当有其他音频播放时, SmartXPlayer自动停止播放.

## 四. 不支持功能

1. 不支持多实例, 仅支持单一实例.

## 五. 架构设计

![structure.jpg](http://p.qtfm.cn/img/structure.jpg)

## 六. 使用说明

1. 配置

    ```
    // 在entry的module.json中的module/abilities下添加下面代码, 声明后台播放配置和依赖权限
    "backgroundModes": [
        "audioPlayback",
        "multiDeviceConnection"
    ]
    "requestPermissions": [
        {
            "name": "ohos.permission.INTERNET"
        },
        {
            "name": "ohos.permission.KEEP_BACKGROUND_RUNNING"
        }
    ]
    ```

2. 构建实例

    ```arkts
    // 构建播放器实例, 并监听相关事件
    let sxplayer = new SXPlayer(getAbilityContext(), {
      enableLog: true,
      bundleName: "fm.qingting.sxplayer.demo",
      abilityName: "EntryAbility",
      playActionCallback: this.callback
    })
    sxplayer.on('eventChange', this.onEventChange)
    sxplayer.on('stateChange', this.onStateChange)
    sxplayer.on('playAudioChange', this.onAudioChange)
    sxplayer.on('positionUpdate', this.onPositionChange)
    sxplayer.on('durationChange', this.onDurationChange)
    sxplayer.on('error', this.onError)
    ```

3. 播放网络音频

    ```arkts 
    let entity: AudioEntry = { url: audio_url }
    let params: PlayParams = {
      audioEntry: [entity],             // 音频播放地址
      playWhenPrepared: true,           // 缓冲好后是否直接播放
      startPosition: 0,                 // 起播位置 (毫秒)
      playSpeed: Speed.SPEED_1_00_X,    // 播放倍速
      hasPrevious: false,               // 是否有上一首 (用于通知栏是否响应上一首按键)
      hasNext: true,                    // 是否有下一首
      isLive: true,                     // 是否为直播流
      metaData: {                       // 用于展示通知栏播放器控制栏
        assetId: "123",
        title: "网络音频",
        subtitle: "网络音频副标题",
        album: "album",
        description: "this is description",
        artist: "艺术家1",
        author: "作者1",
        mediaImage: "imageUrl"
      },
    }
    sxplayer!.play(params)
    ```

4. 播放本地音频

    ```arkts
    // let file = await fs.open(filePath)
    // let fileDescriptor: media.AVFileDescriptor = {
    //   fd: file.fd
    // }
    // https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-media#avfiledescriptor9
    let context = getContext(this) as common.UIAbilityContext;
    let fileDescriptor = await context.resourceManager.getRawFd("grassland_local.mp3");
    let entity: AudioEntry = { fd: fileDescriptor }
    ....同上
    sxplayer!.play(params)
    ```

5. 投播功能

    ```arkts
    // 仅需在页面中添加投播按钮, 其他无需任何配置, sxplayer内部支持无缝投播功能, 连续播放, 无缝流转.
    AVCastPicker({ normalColor: Color.Black, activeColor: Color.Green })
    .width(30)
    .height(30)
    ```

## 七. API介绍

| SXPlayer                         | 介绍                          |
|:---------------------------------|:----------------------------|
| play(params: PlayParams)         | 开始播放, 设置 url/fd 并进行 prepare |
| pause()                          | 暂停播放                        |
| start()                          | 开始播放, 适用于已 prepare 或暂停状态    |
| seek(position: number)           | 跳转到指定进度位置(毫秒)               |
| setSpeed(speed: Speed)           | 设置播放速度                      |
| stop()                           | 手动停止播放并清除地址                 |
| getPosition()                    | 获取当前播放位置（毫秒）                |
| getDuration()                    | 获取音频总时长（毫秒）                 |
| getState()                       | 获取当前播放状态                    |
| getAudioEntity()                 | 获取当前播放的音频信息                 |
| getPlayParams()                  | 获取当前播放参数                    |
| on('eventChange', callback)      | 监听播放事件变化                    |
| off('eventChange', callback)     | 移除播放事件监听                    |
| on('stateChange', callback)      | 监听播放状态变化                    |
| off('stateChange', callback)     | 移除状态变化监听                    |
| on('positionUpdate', callback)   | 监听播放位置更新                    |
| off('positionUpdate', callback)  | 移除位置更新监听                    |
| on('durationChange', callback)   | 监听音频总时长变化                   |
| off('durationChange', callback)  | 移除时长变化监听                    |
| on('playAudioChange', callback)  | 监听当前播放音频变化                  |
| off('playAudioChange', callback) | 移除播放音频变化监听                  |
| on('error', callback)            | 监听播放错误                      |
| off('error', callback)           | 移除错误监听                      |
| release()                        | 释放资源, 不可再次使用实例              |

| SXPlayerConfig(SXPlayer配置项) | 介绍                                                                                                                                                                   |
|:----------------------------|:---------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| enableLog                   | 是否输出日志                                                                                                                                                               |
| bundleName                  | 应用包名（用于构建通知栏播放器被点击时构建[Want](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/want-overview#want%E7%9A%84%E5%AE%9A%E4%B9%89%E4%B8%8E%E7%94%A8%E9%80%94)） |
| abilityName                 | 待启动的 Ability 名称（同上, 用于构建 Want）                                                                                                                                       |
| playActionCallback          | 通知栏播放器中上/下一首按钮点击回调, 开发者应在回调中控制播放切换                                                                                                                                   |

| PlayerEvent(事件)     | 介绍                   |
|:--------------------|:---------------------|
| EVENT_INIT_START    | 初始化开始                |
| EVENT_INIT_DONE     | 初始化完成                |
| EVENT_PREPARE_START | 准备开始                 |
| EVENT_PREPARE_DONE  | 准备完成                 |
| EVENT_START         | 首次开始播放（prepare后进入播放） |
| EVENT_PAUSE         | 播放暂停                 |
| EVENT_PLAY          | 播放继续                 |
| EVENT_SEEK_START    | 跳转开始（seek）           |
| EVENT_SEEK_DONE     | 跳转完成                 |
| EVENT_BUFFER_START  | 缓冲开始                 |
| EVENT_BUFFER_DONE   | 缓冲完成                 |
| EVENT_STOP          | 播放停止                 |
| EVENT_ERROR         | 播放出错                 |
| EVENT_COMPLETE      | 播放完成                 |
| EVENT_RELEASE       | 播放器释放                |

| PlayerState(状态)    | 介绍                                                   |
|:-------------------|:-----------------------------------------------------|
| STATE_INITIALIZING | 初始化中(每次播放都内部将重新构建avplayer实例, 所以每次播放都将重走INITIALIZE状态) |
| STATE_INITIALIZED  | 已初始化                                                 |
| STATE_PREPARING    | 准备中                                                  |
| STATE_PREPARED     | 已准备就绪(可以随时播放)                                        |
| STATE_PLAYING      | 播放中                                                  |
| STATE_PAUSED       | 已暂停                                                  |
| STATE_BUFFERING    | 缓冲中                                                  |
| STATE_SEEKING      | 跳转中（seek）                                            |
| STATE_STOPPED      | 已停止(手动停止播放, 释放资源)                                    |
| STATE_COMPLETED    | 播放完成                                                 |
| STATE_ERROR        | 出现错误                                                 |
| STATE_IDLE         | 空闲状态, 未初始化或已释放                                       |

## 八. 沟通与交流

使用过程中发现任何问题都可以提 Issue/PR 给我们, 我们将非常欢迎.

[https://gitee.com/qingtingfm/smartx-player/issues](https://gitee.com/qingtingfm/smartx-player/issues)

[https://gitee.com/qingtingfm/smartx-player/pulls](https://gitee.com/qingtingfm/smartx-player/pulls)

## 九. 开源协议

本项目基于 [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0.html), 在拷贝和借鉴代码时, 请大家务必注明出处.