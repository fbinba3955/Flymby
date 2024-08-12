import { media } from '@kit.MediaKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { router, window } from '@kit.ArkUI';
import { ScreenUtil } from '../../utils/ScreenUtil';
import { ScreenWidthHeightData } from '../../viewmodel/common/ScreenWidthHeightData';
import UiUtils from '../../utils/UiUtil';
import { MediaSource, PlaybackResponse } from '../../viewmodel/media/PlaybackResponse';
import ResponseResult from '../../api/ResponseResult';
import { MediaRequest } from '../../api/emby/MediaRequest';
import { Common } from '../../api/Common';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';

@Entry
@Component
struct Player {
  xComController: XComponentController = new XComponentController()
  private surfaceID: string = ''; // surfaceID用于播放画面显示，具体的值需要通过Xcomponent接口获取，相关文档链接见上面Xcomponent创建方法
  @State isPlaying: boolean = false;
  avPlayer: media.AVPlayer | undefined = undefined
  routerParams: Record<string, Object> = router.getParams() as Record<string, Object>; // 获取传递过来的参数对象
  // @Prop mediaUrl: string = 'http://101.43.3.128:18888/files/thedouble05.mp4';
  @State mediaUrl: string | undefined = undefined;
  @State itemId: string = this.routerParams['itemId'] as string
  // 播放信息
  @State playbackInfo: PlaybackResponse | undefined = undefined
  // 是否展示控制器面板
  @State showControlPanel: boolean = true

  // @Prop mediaUrl: string = 'http://home.881023.top:5244/d/quark_0265/%E6%9D%A5%E8%87%AA%EF%BC%9A%E5%88%86%E4%BA%AB/%E6%98%AF%E5%81%B6%E7%84%B6%E5%90%97/E01.mkv?sign=MRpQy-BkPBUGd4UpzXy5v_CeYGIQv7MXrk4ivCxA4wo=:0';
  aboutToAppear(): void {
    UiUtils.changeOrientation(getContext(this), 2)
    if (this.itemId) {
      this.getPlaybackInfo()
    } else {
      UiUtils.toast("缺失itemId")
    }
  }

  aboutToDisappear(): void {
    // 销毁播放器
    if (this.avPlayer) {
      this.avPlayer.release()
    }
    UiUtils.changeOrientation(getContext(this), 0)
  }

  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.getPlaybackInfo(this.itemId)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取播放信息失败")
      return
    }
    this.playbackInfo = response.data as PlaybackResponse
    if (this.playbackInfo?.MediaSources?.length > 0) {
      const firstMediaSource: MediaSource = this.playbackInfo.MediaSources[0]
      const playUrlParam: PlayUrlParams = {
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        api_key: Common.embyAccessToken,
        MediaSourceId: firstMediaSource.Id,
        ItemId: this.itemId,
        DeviceId: Common.embyDeviceId,
        Container: firstMediaSource.Container
      }
      this.mediaUrl = MediaRequest.getPlayUrl(playUrlParam)
      console.log("============= getPlaybackInfo", this.mediaUrl)
      // this.prePlay()
    } else {
      UiUtils.toast("无可播放资源")
      return
    }
  }

  // 注册avplayer回调函数
  setAVPlayerCallback(avPlayer: media.AVPlayer) {
    // startRenderFrame首帧渲染回调函数
    avPlayer.on('startRenderFrame', () => {
      console.info(`AVPlayer start render frame`);
    })
    // seek操作结果回调函数
    avPlayer.on('seekDone', (seekDoneTime: number) => {
      console.info(`AVPlayer seek succeeded, seek time is ${seekDoneTime}`);
    })
    // error回调监听函数,当avPlayer在操作过程中出现错误时调用reset接口触发重置流程
    avPlayer.on('error', (err: BusinessError) => {
      console.error(`Invoke avPlayer failed, code is ${err.code}, message is ${err.message}`);
      avPlayer.reset(); // 调用reset重置资源，触发idle状态
    })
    avPlayer.on('videoSizeChange', (width: number, height: number) => {
      // 获取当前屏幕尺寸
      const whData = ScreenUtil.getScreenSize() as ScreenWidthHeightData
      if (whData.error) {
        UiUtils.toast(whData.error)
      } else {
        // 计算视频展示区域
        const screenWidth = whData.width
        const screenHeight = whData.height
        const videoWidth = width
        const videoHeight = height
        // 计算视频的宽高比
        const videoAspectRatio = videoWidth / videoHeight;

        // 根据屏幕宽高比和视频宽高比，确定展示组件的宽高
        let displayWidth: number, displayHeight: number;

        // 屏幕宽高比大于视频宽高比时，以屏幕高度为基准计算宽度
        if (screenWidth / screenHeight > videoAspectRatio) {
          displayHeight = screenHeight;
          displayWidth = screenHeight * videoAspectRatio;
        } else {
          // 屏幕宽高比小于视频宽高比时，以屏幕宽度为基准计算高度
          displayWidth = screenWidth;
          displayHeight = screenWidth / videoAspectRatio;
        }
        console.log(screenWidth + '', screenHeight + '', videoWidth + '', videoHeight + '', displayWidth + '',
          displayHeight + '')
        this.xComController.setXComponentSurfaceRect({ surfaceWidth: displayWidth, surfaceHeight: displayHeight });
      }
    });
    // 状态机变化回调函数
    avPlayer.on('stateChange', async (state: string, reason: media.StateChangeReason) => {
      switch (state) {
        case 'idle': // 成功调用reset接口后触发该状态机上报
          console.info('AVPlayer state idle called.');
          avPlayer.release(); // 调用release接口销毁实例对象
          break;
        case 'initialized': // avplayer 设置播放源后触发该状态上报
          console.info('AVPlayer state initialized called.');
          avPlayer.surfaceId = this.surfaceID; // 设置显示画面，当播放的资源为纯音频时无需设置
          avPlayer.prepare();
          break;
        case 'prepared': // prepare调用成功后上报该状态机
          console.info('AVPlayer state prepared called.');
          avPlayer.play(); // 调用播放接口开始播放
          break;
        case 'playing': // play成功调用后触发该状态机上报
          console.info('AVPlayer state playing called.');
          break;
        case 'paused': // pause成功调用后触发该状态机上报
          console.info('AVPlayer state paused called.');
          avPlayer.play(); // 再次播放接口开始播放
          break;
        case 'completed': // 播放结束后触发该状态机上报
          console.info('AVPlayer state completed called.');
          avPlayer.stop(); //调用播放结束接口
          break;
        case 'stopped': // stop接口成功调用后触发该状态机上报
          console.info('AVPlayer state stopped called.');
          avPlayer.reset(); // 调用reset接口初始化avplayer状态
          break;
        case 'released':
          console.info('AVPlayer state released called.');
          break;
        default:
          console.info('AVPlayer state unknown called:' + state);
          break;
      }
    })
  }

  pause() {
    if (this.avPlayer) {
      this.avPlayer.pause()
      this.isPlaying = false
    }
  }

  play() {
    if (this.avPlayer && !this.isPlaying) {
      this.avPlayer.play()
      this.isPlaying = true;
    }
  }

  // 时长数字(ms)转字符串
  number2time(number: number) {

    if (!number) {
      return '00:00'
    }

    const ms: number = number % 1000
    const second = (number - ms) / 1000
    const s: number = second % 60
    if (second > 60) {
      const m: number = (second - s) / 60 % 60
      return m.toString()
        .padStart(2, '0') + ':' + s.toString()
        .padStart(2, '0')
    }
    return '00:' + s.toString()
      .padStart(2, '0')
  }

  async prePlay() {
    if (this.avPlayer) {
      this.avPlayer.release()
    }
    // 创建avPlayer实例对象
    this.avPlayer = await media.createAVPlayer();
    this.setAVPlayerCallback(this.avPlayer)
    // 设置媒体来源和播放策略
    this.avPlayer.url = this.mediaUrl
  }

  @Builder
  controlPanelView() {
    RelativeContainer() {
      // 底部控制条
      Stack() {
        Column() {
          Row() {
            Row() {
              SymbolGlyph($r('sys.symbol.backward_end_fill'))
                .controlButtonStyle()
              SymbolGlyph($r('sys.symbol.fast_forward'))
                .controlButtonStyle()
            }

            Row() {

            }
            .layoutWeight(1)
          }
          .layoutWeight(1)
          .height("60%")
          .width("100%")
          .alignItems(VerticalAlign.Center)

          Progress({ value: 20, total: 100, type: ProgressType.Linear })
            .style({ strokeWidth: 5, enableSmoothEffect: true })
            .height("50vp")
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .padding({ left: "20vp", right: "20vp" })
        .width("80%")
        .height("100%")
        .backgroundColor($r('app.color.bg_placeholder'))
      }
      .alignRules({
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
      })
      .height("100vp")
      .width("100%")
      .margin({ bottom: "50vp" })
    }.width("100%").height("100%")
  }

  build() {
    Stack() {
      XComponent({
        id: 'videoXComponent',
        type: 'surface',
        controller: this.xComController
      })
        .onLoad(async () => {
          this.xComController.setXComponentSurfaceRect({ surfaceWidth: 0, surfaceHeight: 0 }); // 设置的长宽不是最终的
          this.surfaceID = this.xComController.getXComponentSurfaceId()
        })
      if (this.showControlPanel) {
        this.controlPanelView()
      }
    }
    .width("100%")
    .height("100%")
    // .backgroundColor($r('app.color.background_dark'))
    .backgroundColor("#FFAAFF")
  }
}

export default Player

@Extend(SymbolGlyph)
function controlButtonStyle() {
  .fontSize(20)
  .fontColor([$r('app.color.text_light')])
  .margin({ right: 20 })
}
