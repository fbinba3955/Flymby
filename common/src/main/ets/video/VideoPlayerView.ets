/**
 * 通用视频播放器组件
 * @description: 基于WlPlayer封装的可复用视频播放器组件
 * @author: 系统自动生成
 * @date: 2024/12/16
 */

import { Logger } from '../utils/Logger';
import { window } from "@kit.ArkUI";
import { common } from "@kit.AbilityKit";
import { ControlPanelView } from './ControlPanelView';
import { SubTitleInfo } from '../model/SubTitleInfo';
import { WlTrackInfoBean } from 'libwlmedia/src/main/ets/com/ywl5320/wlmedia/bean/WlTrackInfoBean';

// 播放器状态枚举
export enum VideoPlayerStatus {
  IDLE,
  INITIALIZED,
  PREPARED,
  PLAYING,
  COMPLETED,
  PAUSED,
  STOPPED,
  RELEASED,
  ERROR
}

// 字幕数据模型
export class VideoSubTitleData {
  id?: number;
  startTime?: number;
  endTime?: number;
  text?: string;
}

// 播放器参数
export class VideoPlayerParam {
  mediaUrl?: string; // 媒体URL
  itemName?: string; // 播放内容名称
  subName?: string; // 副标题
  autoPlay?: boolean = true; // 是否自动播放
  showControls?: boolean = true; // 是否显示控制面板
  enableSubtitle?: boolean = true; // 是否启用字幕
  subtitleList?: VideoSubTitleData[]; // 字幕列表

  constructor() {}
}

// 播放器回调接口
export interface VideoPlayerCallback {
  onPrepared?: () => void;
  onPlaying?: () => void;
  onPaused?: () => void;
  onCompleted?: () => void;
  onError?: (error: string) => void;
  onTimeUpdate?: (currentTime: number, totalTime: number) => void;
}

/**
 * 字幕控制器
 */
export class VideoSubTitleViewController {
  startWatch = () => {};
  stopWatch = () => {};
}

/**
 * 字幕显示组件
 */
@Component
struct VideoSubTitleView {
  @Prop subTitleContentList: VideoSubTitleData[] = [];
  @Prop currentTime: number = 0;
  @Prop speed: string = '1f';
  controller: VideoSubTitleViewController = new VideoSubTitleViewController();

  @State currentOneSubTitle: VideoSubTitleData | null = null;
  private watchSubTitleTimer: number = 0;

  aboutToAppear(): void {
    this.controller.startWatch = () => {
      this.startWatchSubTitle();
    };
    this.controller.stopWatch = () => {
      this.stopWatchSubTitle();
    };
  }

  // 开始监听字幕变化
  startWatchSubTitle() {
    this.watchSubTitleTimer = setInterval(() => {
      if (this.subTitleContentList && this.subTitleContentList?.length > 0) {
        const _item = this.subTitleContentList.find((ele, i) => {
          return (ele?.startTime || 9999999999) <= this.currentTime && (ele.endTime || -1) >= this.currentTime;
        });
        if (!_item || (this.currentOneSubTitle as VideoSubTitleData)?.id === _item?.id) {
          return;
        }
        this.currentOneSubTitle = _item;
        Logger.info("字幕显示 id:", this.currentOneSubTitle?.id + "");
      }
    }, 10);
  }

  stopWatchSubTitle() {
    clearInterval(this.watchSubTitleTimer);
  }

  build() {
    if (this.currentOneSubTitle?.text) {
      Column() {
        Text(this.currentOneSubTitle?.text || '')
          .fontSize(18)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor(Color.Black)
      .opacity(0.6)
      .padding({
        left: 10,
        right: 10,
        top: 5,
        bottom: 5
      })
    }
  }
}

/**
 * 信息显示组件
 */
@Component
struct VideoInfoShowView {
  @Prop centerTextShow: boolean = false;
  @Prop centerText: string = '';
  @Prop currentTime: number = 0;
  @Prop speed: string = '1f';
  @Prop subTitleContentList: VideoSubTitleData[] = [];
  subTitleViewController: VideoSubTitleViewController = new VideoSubTitleViewController();

  build() {
    RelativeContainer() {
      // 屏幕中间的提示
      if (this.centerTextShow) {
        Column() {
          Text(this.centerText)
            .fontSize(24)
            .fontColor(Color.White)
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 10,
          right: 10,
          top: 5,
          bottom: 5
        })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor(Color.Black)
        .opacity(0.6)
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
          'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
          'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
          bias: { vertical: 0.25 }
        })
      }

      // 字幕显示区域
      Column() {
        VideoSubTitleView({
          currentTime: this.currentTime,
          speed: this.speed,
          subTitleContentList: this.subTitleContentList,
          controller: this.subTitleViewController,
        })
      }
      .alignRules({
        bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
        left: { anchor: "__container__", align: HorizontalAlign.Start },
        right: { anchor: "__container__", align: HorizontalAlign.End },
        top: { anchor: "__container__", align: VerticalAlign.Top },
        bias: { vertical: 0.85 }
      })
      .width("auto")
      .height("auto")
    }
    .width("100%")
    .height("100%")
  }
}

/**
 * 通用视频播放器组件
 */
@Component
export struct VideoPlayerView {
  @Prop param: VideoPlayerParam = new VideoPlayerParam();
  @State @Watch('watchPlayStatusChange') playerStatus: VideoPlayerStatus = VideoPlayerStatus.IDLE;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
  @State centerText: string = '--';
  @State centerTextShow: boolean = false;
  @State speed: string = '1f';
  @State windowWidth: number = 0;
  @State windowHeight: number = 0;
  @State currentNetDxSpeed: string = '0 KB/s';
  @State loadingSubTitle: boolean = false;

  // 字幕和音轨相关
  @State subtitleTracks: SubTitleInfo[] = [];
  @State videoTracks: WlTrackInfoBean[] = [];
  @State audioTracks: WlTrackInfoBean[] = [];
  @State currentSubTitleIndex: number = -1;
  @State currentAudioTrackIndex: number = -1;

  private mWindow: window.Window | undefined = undefined;
  private mSubTitleViewController: VideoSubTitleViewController = new VideoSubTitleViewController();
  private callback?: VideoPlayerCallback;

  // 设置播放器回调
  setCallback(callback: VideoPlayerCallback) {
    this.callback = callback;
  }

  watchPlayStatusChange() {
    switch (this.playerStatus) {
      case VideoPlayerStatus.PREPARED:
        this.callback?.onPrepared?.();
        break;
      case VideoPlayerStatus.PLAYING:
        this.callback?.onPlaying?.();
        break;
      case VideoPlayerStatus.PAUSED:
        this.callback?.onPaused?.();
        break;
      case VideoPlayerStatus.COMPLETED:
        this.callback?.onCompleted?.();
        break;
      case VideoPlayerStatus.ERROR:
        this.callback?.onError?.('播放出错');
        break;
    }
  }

  aboutToAppear() {
    this.initWindowEvent();
    this.init();
  }

  aboutToDisappear() {
    this.cleanup();
  }

  initWindowEvent() {
    try {
      let context = getContext(this) as common.UIAbilityContext;
      let win = context.windowStage.getMainWindowSync();
      this.mWindow = win;
      this.mWindow?.setWindowLayoutFullScreen(true);
      this.mWindow?.on("windowSizeChange", (size) => {
        this.windowWidth = size.width;
        this.windowHeight = size.height;
      });

      // 获取初始窗口尺寸
      const properties = this.mWindow?.getWindowProperties();
      if (properties) {
        this.windowWidth = properties.windowRect.width;
        this.windowHeight = properties.windowRect.height;
      }
    } catch (error) {
      Logger.error('初始化窗口事件失败:', error);
    }
  }

  async init() {
    try {
      Logger.info('初始化视频播放器');
      this.playerStatus = VideoPlayerStatus.INITIALIZED;

      // 初始化字幕数据
      this.initSubtitleTracks();

      if (this.param.mediaUrl) {
        await this.loadVideo(this.param.mediaUrl);
      }
    } catch (error) {
      Logger.error('初始化播放器失败:', error);
      this.playerStatus = VideoPlayerStatus.ERROR;
    }
  }

  // 初始化字幕轨道
  initSubtitleTracks() {
    if (this.param.subtitleList && this.param.subtitleList.length > 0) {
      this.subtitleTracks = this.param.subtitleList.map((item, index) => {
        const subtitleInfo = new SubTitleInfo();
        subtitleInfo.title = `字幕 ${index + 1}`;
        subtitleInfo.subTitle = item.text || '';
        return subtitleInfo;
      });
    }
  }

  async loadVideo(url: string) {
    try {
      Logger.info('加载视频:', url);
      this.playerStatus = VideoPlayerStatus.PREPARED;
      // 设置默认总时长
      this.totalTime = 3600000; // 1小时，实际应从媒体文件获取

      if (this.param.autoPlay) {
        await this.play();
      }
    } catch (error) {
      Logger.error('加载视频失败:', error);
      this.playerStatus = VideoPlayerStatus.ERROR;
    }
  }

  async play(): Promise<void> {
    try {
      Logger.info('开始播放');
      this.playerStatus = VideoPlayerStatus.PLAYING;
      this.startTimeUpdate();
    } catch (error) {
      Logger.error('播放失败:', error);
      this.playerStatus = VideoPlayerStatus.ERROR;
    }
  }

  pause(): void {
    try {
      Logger.info('暂停播放');
      this.playerStatus = VideoPlayerStatus.PAUSED;
    } catch (error) {
      Logger.error('暂停失败:', error);
    }
  }

  stop(): void {
    try {
      Logger.info('停止播放');
      this.playerStatus = VideoPlayerStatus.STOPPED;
    } catch (error) {
      Logger.error('停止失败:', error);
    }
  }

  seekTo(timeMs: number): void {
    try {
      Logger.info('跳转到:', timeMs + "");
      this.currentTime = timeMs;
    } catch (error) {
      Logger.error('跳转失败:', error);
    }
  }

  // 开始时间更新
  startTimeUpdate() {
    setInterval(() => {
      if (this.playerStatus === VideoPlayerStatus.PLAYING) {
        this.currentTime += 1000; // 每秒增加1秒
        this.callback?.onTimeUpdate?.(this.currentTime, this.totalTime);
      }
    }, 1000);
  }

  // 快进
  fastForward(seekTime: number): void {
    if (seekTime === -1) {
      // 双击快进10秒
      seekTime = 10000;
    }
    const newTime = Math.min(this.currentTime + seekTime, this.totalTime);
    this.seekTo(newTime);
    this.centerTextShow = true;
    this.centerText = `快进 ${seekTime / 1000}秒`;
    setTimeout(() => {
      this.centerTextShow = false;
    }, 1000);
  }

  // 快退
  backForward(seekTime: number): void {
    if (seekTime === -1) {
      // 双击快退10秒
      seekTime = 10000;
    }
    const newTime = Math.max(this.currentTime - seekTime, 0);
    this.seekTo(newTime);
    this.centerTextShow = true;
    this.centerText = `快退 ${seekTime / 1000}秒`;
    setTimeout(() => {
      this.centerTextShow = false;
    }, 1000);
  }

  // 上一集
  lastEpisode(): void {
    Logger.info('播放上一集');
    // 实现上一集逻辑
  }

  // 下一集
  nextEpisode(): void {
    Logger.info('播放下一集');
    // 实现下一集逻辑
  }

  // 切换屏幕模式
  changeScreenMode(): void {
    try {
      Logger.info('切换屏幕模式');
      // 实现屏幕旋转逻辑
    } catch (error) {
      Logger.error('切换屏幕模式失败:', error);
    }
  }

  // 滑动进度条
  onSliding(value: number): void {
    this.centerTextShow = true;
    this.centerText = this.formatTime(value) + "/" + this.formatTime(this.totalTime);
  }

  // 滑动结束
  onSlideOver(value: number): void {
    this.seekTo(value);
    this.centerTextShow = false;
  }

  // 字幕切换
  onCurrentSubTitleChange(index: number, subtitleInfo: SubTitleInfo): void {
    this.currentSubTitleIndex = index;
    Logger.info(`切换字幕: ${index} - ${subtitleInfo.title}`);
  }

  // 音轨切换
  onCurrentAudioTrackChange(index: number, trackInfo: WlTrackInfoBean): void {
    this.currentAudioTrackIndex = index;
    Logger.info(`切换音轨: ${index} - ${trackInfo.language}`);
  }

  // 播放速度切换
  onSpeedChange(speed: string): void {
    this.speed = speed;
    Logger.info(`切换播放速度: ${speed}`);
  }

  cleanup() {
    this.mSubTitleViewController?.stopWatch();
  }

  build() {
    NavDestination() {
      Stack() {
        // 最底层，播放视频
        Column() {
          Text('视频播放区域')
            .fontSize(16)
            .fontColor(Color.White)
        }
        .width("100%")
        .height("100%")
        .backgroundColor(Color.Black)
        .justifyContent(FlexAlign.Center)

        // 控制面板层
        if (this.param.showControls) {
          ControlPanelView({
            canLast: true,
            canNext: true,
            subtitleTracks: this.subtitleTracks,
            videoTracks: this.videoTracks,
            audioTracks: this.audioTracks,
            currentSubTitleIndex: this.currentSubTitleIndex,
            currentAudioTrackIndex: this.currentAudioTrackIndex,
            speed: this.speed,
            currentTime: this.currentTime,
            totalTime: this.totalTime,
            playing: this.playerStatus === VideoPlayerStatus.PLAYING,
            itemName: this.param.itemName || '视频播放',
            subName: this.param.subName || '',
            currentNetDxSpeed: this.currentNetDxSpeed,
            loadingSubTitle: this.loadingSubTitle,
            windowHeight: this.windowHeight,
            windowWidth: this.windowWidth,
            fastForward: (seekTime: number) => this.fastForward(seekTime),
            backForward: (seekTime: number) => this.backForward(seekTime),
            nextEpisode: () => this.nextEpisode(),
            lastEpisode: () => this.lastEpisode(),
            changeScreenMode: () => this.changeScreenMode(),
            onSlideOver: (value: number) => this.onSlideOver(value),
            onSliding: (value: number) => this.onSliding(value),
            pause: () => this.pause(),
            play: () => this.play(),
            onSpeedChange: (speed: string) => this.onSpeedChange(speed),
            onCurrentSubTitleChange: (index: number, subtitleInfo: SubTitleInfo) => this.onCurrentSubTitleChange(index, subtitleInfo),
            onCurrentAudioTrackChange: (index: number, trackInfo: WlTrackInfoBean) => this.onCurrentAudioTrackChange(index, trackInfo),
          })
        }

        // 信息显示层
        if (this.param.showControls) {
          VideoInfoShowView({
            centerTextShow: this.centerTextShow,
            centerText: this.centerText,
            currentTime: this.currentTime,
            speed: this.speed,
            subTitleContentList: this.param.subtitleList || [],
            subTitleViewController: this.mSubTitleViewController
          })
        }
      }
      .width("100%")
      .height("100%")
      .backgroundColor(Color.Black)
    }
    .hideTitleBar(true)
  }

  // 格式化时间显示
  private formatTime(timeMs: number): string {
    const totalSeconds = Math.floor(timeMs / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    if (hours > 0) {
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    }
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }
}
