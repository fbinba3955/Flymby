import { media } from '@kit.MediaKit';
import { mediaquery, router, window } from '@kit.ArkUI';
import UiUtils from '../../utils/UiUtil';
import { MediaSource, PlaybackResponse } from '../../viewmodel/media/PlaybackResponse';
import ResponseResult from '../../api/ResponseResult';
import { MediaRequest } from '../../api/emby/MediaRequest';
import { Common } from '../../api/Common';
import { PlayUrlParams } from '../../viewmodel/media/PlayUrlParams';
import { Item } from '../../viewmodel/home/ResumesResponse';
import { Logger } from '@ohos/common';
import StringUtil from '../../utils/StringUtil';
import { ShowsEpisodesRequest } from '../../viewmodel/request/ShowsEpisodesRequest';
import { EpisodesItem, EpisodesResponse } from '../../viewmodel/response/EpisodesResponse';
import to from '../../utils/to';
import { EpisodesRequest } from '../../viewmodel/request/EpisodesRequest';
import { EpisodeDetailResponse } from '../../viewmodel/response/EpisodeDetailResponse';
import { common } from '@kit.AbilityKit';
import { statistics } from '@kit.NetworkKit';
import {
  IjkMediaPlayer,
  LogUtils,
  OnBufferingUpdateListener,
  OnCompletionListener,
  OnErrorListener,
  OnInfoListener,
  OnPreparedListener,
  OnSeekCompleteListener,
  OnVideoSizeChangedListener
} from '@ohos/ijkplayer';
import LoadingDialogView from '../../view/Dialog/LoadingDialogView';
import { BusinessError } from '@kit.BasicServicesKit';
import { PreferencesManager } from '../../utils/PreferencesManager';
import { WidthHeightData } from '../../viewmodel/common/WidthHeightData';
import { PlayerParam } from '../../viewmodel/navigation-param/PlayerParam';

enum PlayStatus {
  INIT,
  PLAY,
  PAUSE,
  DONE
}

let updateProgressTimer: number = 0;
let PROGRESS_MAX_VALUE: number = 100;

//单例模式
let mIjkMediaPlayer = IjkMediaPlayer.getInstance();

@Builder
export function IjkPlayerBuilder(name: string, playerParam: PlayerParam) {
  IjkPlayer({ param: playerParam })
}

@Component
export struct IjkPlayer {
  param: PlayerParam = new PlayerParam()
  @Consume('navPathStack') navPathStack: NavPathStack
  @State source: string = 'emby' // 播放源 emby or onlyPlay
  @State playerType: string = 'ijkPlayer' // 播放器类型 avPlayer ijkPlayer
  @State mContext: object | undefined = undefined
  private preferencesManager?: PreferencesManager
  xComController: XComponentController = new XComponentController()
  listener: mediaquery.MediaQueryListener | undefined = undefined
  private surfaceID: string = ''; // surfaceID用于播放画面显示，具体的值需要通过Xcomponent接口获取，相关文档链接见上面Xcomponent创建方法
  avPlayer: media.AVPlayer | undefined = undefined
  @State mediaUrl: string | undefined = undefined
  @State videoType: string = 'Series'
  @State itemId: string | undefined = undefined
  @State itemName: string | undefined = undefined
  @State subName: string | undefined = undefined
  @State seasonId: string | undefined = undefined
  @State mEpisodesInfo: EpisodesResponse | undefined = undefined // 各集数的信息
  @State mEpisodeDetail: EpisodeDetailResponse | undefined = undefined
  @State mCurrentEpisodeInfo: Item | EpisodesItem | undefined = undefined // 各集数的信息
  @State @Watch('changeCurrentIndex') mCurrentIndex: number = 0
  @State mCanLast: boolean = false
  @State mCanNext: boolean = false
  @State mEpisodeList: EpisodesItem[] | undefined = undefined
  // 播放信息
  @State playbackInfo: PlaybackResponse | undefined = undefined
  // 是否展示控制器面板
  @State showControlPanel: boolean = false
  seekOverPlay: boolean = false // seek完成后，开始播放
  @State screenMode: window.Orientation = window.Orientation.USER_ROTATION_LANDSCAPE // 横竖屏,默认横屏
  controlPanelShowEventId: number | undefined = undefined
  @State @Watch("changeSpeed") speed: string = '1f';
  videoWidth: number = 0
  videoHeight: number = 0
  @State windowWidth: number = 0
  windowHeight: number = 0
  mWindow: window.Window | undefined = undefined
  reportProgressListener: number = 0
  // ijk
  @State CONTROL_PlayStatus: PlayStatus = PlayStatus.INIT;
  @State mDestroyPage: boolean = false;
  @State progressValue: number = 0;
  @State currentTime: number = 0;
  @State totalTime: number = 0;
  @State slideEnable: boolean = false;
  @State loadingVisible: Visibility = Visibility.None;
  @State replayVisible: Visibility = Visibility.None;
  @State aspRatio: number = 0.5;
  @State oldSeconds: number = 0;
  @State isSeekTo: boolean = false;
  @State isCurrentTime: boolean = false;
  @State centerText: string = '--';
  @State centerTextShow: boolean = false // 中间提示文本是否显示
  @State controlPanelShowCountDownTime: number = 0 // 控制面板展示倒计时
  // 网速
  @State currentNetDxSpeed: string = '0KB/s';
  // 前一次的流量
  lastRxBytes: number = -1;
  isWatchSpeed: boolean = false
  loadingController: CustomDialogController = new CustomDialogController({
    builder: LoadingDialogView({ loadingText: '加载中…' }),
    autoCancel: true,
    customStyle: true,
  })

  showLoadingWithSpeed() {
    this.loadingController.open()
    this.isWatchSpeed = true
    this.startWatchSpeed()
  }

  hideLoadingWithSpeed() {
    this.isWatchSpeed = false
    this.loadingController.close()
  }

  // 开始监控网速
  async startWatchSpeed() {
    statistics.getAllRxBytes((error: BusinessError, stats: number) => {
      Logger.info("startWatchSpeed" + " - getUidRxBytes stats:" + stats + " error:" + error?.code)
      if (!error) {
        if (this.lastRxBytes >= 0) {
          this.currentNetDxSpeed = StringUtil.formatSpeed(stats - this.lastRxBytes)
          Logger.info("currentNetSpeed:" + this.currentNetDxSpeed)
        }
        this.lastRxBytes = stats
      }
    })
    setTimeout(() => {
      this.startWatchSpeed()
    }, 1000)
  }

  initWindowEvent() {
    let context = getContext(this) as common.UIAbilityContext;
    let win = context.windowStage.getMainWindowSync();
    this.mWindow = win
    this.mWindow?.setWindowLayoutFullScreen(true)
    this.mWindow?.on("windowSizeChange", size => {
      this.windowWidth = size.width
      this.windowHeight = size.height
      if (this.windowWidth > this.windowHeight) {
        this.screenMode = window.Orientation.USER_ROTATION_LANDSCAPE
      } else {
        this.screenMode = window.Orientation.USER_ROTATION_PORTRAIT
      }
      this.autoFixVideoSize()
    })
    const whData: WidthHeightData = UiUtils.getWindowWH(this.mWindow)
    this.windowWidth = whData.width
    this.windowHeight = whData.height
  }

  // 设置窗口方向
  setOrientation(orientation: number) {
    this.mWindow?.setPreferredOrientation(orientation).then((data) => {
      console.log('setWindowOrientation: ' + orientation + ' Succeeded. Data: ' + JSON.stringify(data));
    }).catch((err: string) => {
      console.log('setWindowOrientation: Failed. Cause: ' + JSON.stringify(err));
    });
  }

  async init() {
    this.itemId = this.param.itemId
    this.itemName = this.param.itemName
    // 电影与剧集判断
    this.videoType = this.param.videoType || ''
    if (this.videoType === 'Series' || this.videoType === 'Episode') {
      const data = await to(this.doGetCurrentEpDetail()).finally(() => {
      })
      if (data.error !== null) {
        UiUtils.toast("获取当前集数详情失败")
        return
      }
      this.mEpisodeDetail = data.result as EpisodeDetailResponse
      this.seasonId = this.mEpisodeDetail?.SeasonId
      const data2 = await to(this.doGetShowsEpisodes()).finally(() => {
      })
      if (data2.error !== null) {
        UiUtils.toast("获取剧集集数失败")
        return
      }
      this.mEpisodesInfo = data2.result as EpisodesResponse
      this.mCurrentEpisodeInfo = this.mEpisodesInfo?.Items?.find(ele => ele.Id === this.itemId) as Item
      this.itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      this.subName = this.mCurrentEpisodeInfo?.Name
      if (this.mCurrentEpisodeInfo) {
        this.getPlaybackInfo()
      }
    } else if (this.videoType === 'list') {
      this.mEpisodeList = this.param.items
      this.mCurrentIndex = this.param.currentIndex || 0 // 触发watch
    } else {
      const data = await to(this.doGetCurrentEpDetail()).finally(() => {
      })
      if (data.error !== null) {
        UiUtils.toast("获取当前集数详情失败")
        return
      }
      this.mEpisodeDetail = data.result as EpisodeDetailResponse
      this.getPlaybackInfo()
    }
  }

  // 切换集数
  changeCurrentIndex() {
    if (this.mCurrentIndex > 0) {
      this.mCurrentEpisodeInfo = this.mEpisodeList?.find(ele => ele.IndexNumber === this.mCurrentIndex) as EpisodesItem
      this.itemId = this.mCurrentEpisodeInfo?.Id
      this.itemName =
        `${this.mCurrentEpisodeInfo?.SeriesName} - ${this.mCurrentEpisodeInfo?.SeasonName} - 第 ${this.mCurrentEpisodeInfo?.IndexNumber} 集`
      this.subName = this.mCurrentEpisodeInfo?.Name
      UiUtils.toast('开始播放:' + this.itemName + " - " + this.subName)
      if (this.mCurrentEpisodeInfo) {
        this.getPlaybackInfo()
      }
      // 刷新上一集按钮状态
      this.changeLastButtonStatue()
      // 刷新下一集按钮状态
      this.changeNextButtonStatue()
    }
  }

  playOnly() {
    this.mediaUrl = this.param.mediaUrl
    this.itemName = this.param.itemName
    this.startPlayOrResumePlay()
  }

  // 获取集数信息
  async doGetShowsEpisodes() {
    const params: ShowsEpisodesRequest = {
      UserId: Common.getUserId(),
      SeasonId: this.seasonId || '',
      EnableUserData: 'true'
    }
    const response: ResponseResult = await MediaRequest.getShowsEpisodes(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取剧集集数失败")
      return
    }
    return response?.data as EpisodesResponse
  }

  // 获取当前集数详情
  async doGetCurrentEpDetail() {
    const params: EpisodesRequest = {
      userId: Common.getUserId(),
      itemId: this.itemId || ''
    }
    const response: ResponseResult = await MediaRequest.getEpisodeDetail(params)
    if (response.errorCode !== 0) {
      UiUtils.toast("获取当前集数详情失败")
      return Error("获取当前集数详情失败")
    }
    return response?.data as EpisodeDetailResponse
  }

  // 获取播放信息
  async getPlaybackInfo() {
    const response: ResponseResult = await MediaRequest.getPlaybackInfo(this.itemId || '')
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
      console.log("============= getPlaybackInfo", this.playbackInfo, this.mediaUrl)
      // this.setPlayUrl()
      this.startPlayOrResumePlay(true)
    } else {
      UiUtils.toast("无可播放资源")
      return
    }
  }

  // 开始播放时，报告给服务器
  async doReportPlay(playbackPositionTicks: number) {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportPlaybackStart({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: playbackPositionTicks || 0,
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放失败")
        return
      }
    }
  }

  // 播放中，更新播放进度
  async doReportProgress() {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportProgress({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: StringUtil.ms2Ticks(this.currentTime),
        IsPaused: this.CONTROL_PlayStatus === PlayStatus.PAUSE,
        VolumeLevel: 100,
        CanSeek: true
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放进度失败")
        return
      }
    }
  }

  // 报告播放结束
  async doReportStop() {
    if (this.playbackInfo?.MediaSources[0]) {
      const firstMediaSource: MediaSource = this.playbackInfo?.MediaSources[0]
      const response: ResponseResult = await MediaRequest.reportPlaybackStopped({
        ItemId: this.itemId,
        PlaySessionId: this.playbackInfo?.PlaySessionId,
        MediaSourceId: firstMediaSource.Id,
        PositionTicks: StringUtil.ms2Ticks(this.currentTime),
      })
      if (response.errorCode !== 0) {
        Logger.warn("报告播放结束失败")
        return
      }
    }
  }

  // 开始定时轮训上报播放进度
  startReportProgress() {
    let that = this;
    clearInterval(this.reportProgressListener)
    this.reportProgressListener = setInterval(() => {
      if (that.CONTROL_PlayStatus === PlayStatus.PLAY) {
        that.doReportProgress();
      }
    }, 15 * 1000);
  }

  stopReportProgress() {
    clearInterval(this.reportProgressListener)
  }

  destroyWindowEvent() {
    window.getLastWindow(getContext(this)).then(window => {
      window.off("windowSizeChange")
    })
  }

  // 横竖屏转换
  changeScreenMode() {
    if (this.screenMode === window.Orientation.USER_ROTATION_LANDSCAPE) {
      this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
    } else if (this.screenMode === window.Orientation.USER_ROTATION_PORTRAIT) {
      this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
    }
  }

  // 设置播放速度
  changeSpeed() {
    mIjkMediaPlayer.setSpeed(this.speed)
    // 把当前使用的播放速度存入Preference
    // this.preferencesManager?.put("playSpeed", this.speed)
    // this.preferencesManager?.flush()
  }

  // 展示控制面板或者刷新控制面板
  showAndRefreshControlPanel() {
    this.controlPanelShowCountDownTime = 8
    Logger.info("showAndRefreshControlPanel")
    clearTimeout(this.controlPanelShowEventId)
    if (this.showControlPanel) {
      this.showControlPanel = false
    } else {
      this.showControlPanel = true
      this.controlPanelShowEventId = setInterval(() => {
        this.controlPanelShowCountDownTime -= 1
        if (this.controlPanelShowCountDownTime <= 0) {
          this.controlPanelShowCountDownTime = 0
          this.showControlPanel = false
          clearInterval(this.controlPanelShowEventId)
          this.controlPanelShowEventId = undefined
        }
      }, 1000)
    }
  }

  refreshControlPanelCountDownTime() {
    this.controlPanelShowCountDownTime = 8
  }

  forceHideControlPanel() {
    clearInterval(this.controlPanelShowEventId)
    this.controlPanelShowEventId = undefined
    this.showControlPanel = false
  }

  // 重新计算播放器宽高
  autoFixVideoSize() {
    // 计算视频展示区域
    const screenWidth = this.windowWidth
    const screenHeight = this.windowHeight
    const videoWidth = this.videoWidth
    const videoHeight = this.videoHeight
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
    Logger.info("=========== autoFixVideoSize",
      screenWidth + ' ' + screenHeight + ' ' + videoWidth + ' ' + videoHeight + ' ' + displayWidth + " " +
        displayHeight)
    this.xComController.setXComponentSurfaceRect({ surfaceWidth: displayWidth, surfaceHeight: displayHeight });
    // this.xComController.setXComponentSurfaceRect({ surfaceWidth: 1600, surfaceHeight: 900 });
  }

  // 播放与暂停 或者 重置后播放其他内容
  private startPlayOrResumePlay(reset = false) {
    this.mDestroyPage = false;
    if (reset) {
      this.stopReportProgress()
      this.doReportStop()
      this.hideLoadingWithSpeed()
      // 销毁播放器
      if (this.avPlayer) {
        this.avPlayer.release()
      }
      if (this.playerType === 'ijkPlayer') {
        this.stop()
      }
      this.CONTROL_PlayStatus = PlayStatus.INIT;
    }
    console.log("startPlayOrResumePlay start CONTROL_PlayStatus:" + this.CONTROL_PlayStatus)
    if (this.CONTROL_PlayStatus == PlayStatus.INIT) {
      this.stopProgressTask();
      this.startProgressTask();
      this.play();
    }
    if (this.CONTROL_PlayStatus == PlayStatus.PAUSE) {
      mIjkMediaPlayer.start();
      this.setProgress()
    }
    this.CONTROL_PlayStatus = PlayStatus.PLAY;
  }

  private startProgressTask() {
    let that = this;
    updateProgressTimer = setInterval(() => {
      console.log("startProgressTask");
      if (!that.mDestroyPage) {
        that.setProgress();
      }
    }, 300);
  }

  private stopProgressTask() {
    console.log("stopProgressTask");
    clearInterval(updateProgressTimer);
  }

  private setProgress() {
    let position = mIjkMediaPlayer.getCurrentPosition();
    let duration = mIjkMediaPlayer.getDuration();
    let pos = 0;
    if (duration > 0) {
      this.slideEnable = true;
      let curPercent = position / duration;
      pos = curPercent * 100;
      this.progressValue = pos;
    }
    console.log("setProgress position:" + position + ",duration:" + duration + ",progressValue:" + pos);
    this.totalTime = duration;
    if (position > duration) {
      position = duration;
    }
    this.isCurrentTime = true;
    this.currentTime = position;
    this.isCurrentTime = false
  }

  stop() {
    this.CONTROL_PlayStatus = PlayStatus.INIT;
    mIjkMediaPlayer.stop();
    mIjkMediaPlayer.release();
    this.stopProgressTask();
  }

  play() {
    let that = this;
    // 如果播放视频，调用setContext接口，参数1为XComponent回调的context， 可选参数2为XComponent的id属性值
    mIjkMediaPlayer.setContext(this.mContext, "xcomponentId");
    // 如果只播放音频，则调用setAudioId接口，参数为音频对象的id
    // mIjkMediaPlayer.setAudioId('audioIjkId');
    // 设置debug模式
    mIjkMediaPlayer.setDebug(false);
    // 初始化配置
    mIjkMediaPlayer.native_setup();
    // 设置视频源
    mIjkMediaPlayer.setDataSource(this.mediaUrl);
    // 设置视频源http请求头
    // let headers = new Map([
    //   ["user_agent", "Mozilla/5.0 BiliDroid/7.30.0 (bbcallen@gmail.com)"],
    //   ["referer", "https://www.bilibili.com"]
    // ]);
    // mIjkMediaPlayer.setDataSourceHeader(headers);
    // 使用精确寻帧 例如，拖动播放后，会寻找最近的关键帧进行播放，很有可能关键帧的位置不是拖动后的位置，而是较前的位置.可以设置这个参数来解决问题
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "enable-accurate-seek", "1");
    // 预读数据的缓冲区大小
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max-buffer-size", "102400");
    // 停止预读的最小帧数
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "min-frames", "100");
    // 启动预加载
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "start-on-prepared", "1");
    // 设置无缓冲，这是播放器的缓冲区，有数据就播放
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "packet-buffering", "0");
    // 跳帧处理,放CPU处理较慢时，进行跳帧处理，保证播放流程，画面和声音同步
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "framedrop", "5");
    // 最大缓冲cache是3s， 有时候网络波动，会突然在短时间内收到好几秒的数据
    // 因此需要播放器丢包，才不会累积延时
    // 这个和第三个参数packet-buffering无关。
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max_cached_duration", "3000");
    // 无限制收流
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "infbuf", "1");
    // 屏幕常亮
    mIjkMediaPlayer.setScreenOnWhilePlaying(true);
    // 设置超时
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "connect_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "listen_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "addrinfo_timeout", "10000000");
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_FORMAT, "dns_cache_timeout", "10000000");

    // mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "sync", "audio");  // 同步到音频
    // mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "max-fps", '30');  // 设置为30帧/秒
    // 启用 audio-sync 参数可以强制音频同步
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "audio-sync", "1");

    // 开启硬件解码
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "mediacodec_all_videos", "1");

    // 倍速播放
    mIjkMediaPlayer.setOption(IjkMediaPlayer.OPT_CATEGORY_PLAYER, "soundtouch", "1");
    mIjkMediaPlayer.setSpeed("1f");

    let mOnVideoSizeChangedListener: OnVideoSizeChangedListener = {
      onVideoSizeChanged(width: number, height: number, sar_num: number, sar_den: number) {
        that.aspRatio = width / height;
        LogUtils.getInstance()
          .LOGI("setOnVideoSizeChangedListener-->go:" + width + "," + height + "," + sar_num + "," + sar_den)
        that.videoWidth = width
        that.videoHeight = height
        that.autoFixVideoSize()
      }
    }
    mIjkMediaPlayer.setOnVideoSizeChangedListener(mOnVideoSizeChangedListener);

    let mOnPreparedListener: OnPreparedListener = {
      onPrepared() {
        LogUtils.getInstance().LOGI("setOnPreparedListener-->go");
        // 准备完成，获取视频总时长
        that.totalTime = mIjkMediaPlayer.getDuration();
        // 定位到上次播放位置
        let _playedPercentage = 0
        let _playbackPositionTicks = 0
        if (that.mEpisodeDetail) {
          _playedPercentage = that.mEpisodeDetail?.UserData?.PlayedPercentage || 0
          _playbackPositionTicks = that.mEpisodeDetail?.UserData?.PlaybackPositionTicks || 0
        } else if (that.mCurrentEpisodeInfo) {
          _playedPercentage = that.mCurrentEpisodeInfo?.UserData?.PlayedPercentage || 0
          _playbackPositionTicks = that.mCurrentEpisodeInfo?.UserData?.PlaybackPositionTicks || 0
        }
        if (_playedPercentage > 0) {
          that.currentTime = that.totalTime * _playedPercentage / 100
          mIjkMediaPlayer.seekTo(that.currentTime + "");
        }
        // 报告开始播放
        that.doReportPlay(_playbackPositionTicks)
        // 开始循环上报播放进度
        that.startReportProgress()
        // 隐藏加载对话框
        that.hideLoadingWithSpeed()
        // 播放之前先设置下速度
        that.changeSpeed()
      }
    }
    mIjkMediaPlayer.setOnPreparedListener(mOnPreparedListener);

    let mOnCompletionListener: OnCompletionListener = {
      onCompletion() {
        LogUtils.getInstance().LOGI("OnCompletionListener-->go")
        that.currentTime = mIjkMediaPlayer.getDuration();
        that.progressValue = PROGRESS_MAX_VALUE;
        that.stop()
        that.nextEpisode()
      }
    }
    mIjkMediaPlayer.setOnCompletionListener(mOnCompletionListener);

    let mOnBufferingUpdateListener: OnBufferingUpdateListener = {
      onBufferingUpdate(percent: number) {
        Logger.info("OnBufferingUpdateListener:", percent + "")
      }
    }
    mIjkMediaPlayer.setOnBufferingUpdateListener(mOnBufferingUpdateListener);

    let mOnSeekCompleteListener: OnSeekCompleteListener = {
      onSeekComplete() {
        Logger.info("OnSeekCompleteListener-->go", "")
        // that.startPlayOrResumePlay();
        // 速度太快了 加个延迟
        setTimeout(() => {
          that.centerTextShow = false
          that.centerText = ""
        }, 500)
      }
    }
    mIjkMediaPlayer.setOnSeekCompleteListener(mOnSeekCompleteListener);

    let mOnInfoListener: OnInfoListener = {
      onInfo(what: number, extra: number) {
        Logger.info("OnInfoListener-->go:", what + "===" + extra)
      }
    }
    mIjkMediaPlayer.setOnInfoListener(mOnInfoListener);

    let mOnErrorListener: OnErrorListener = {
      onError(what: number, extra: number) {
        Logger.warn("OnErrorListener-->go:", what + "===" + extra)
        that.hideLoadingWithSpeed()
        UiUtils.toast("亲，视频播放异常，系统开小差咯");
      }
    }
    mIjkMediaPlayer.setOnErrorListener(mOnErrorListener);

    mIjkMediaPlayer.setMessageListener();

    this.showLoadingWithSpeed()
    mIjkMediaPlayer.prepareAsync()

    mIjkMediaPlayer.start()
  }

  pause() {
    if (mIjkMediaPlayer?.isPlaying()) {
      mIjkMediaPlayer?.pause()
      this.CONTROL_PlayStatus = PlayStatus.PAUSE;
    }
  }

  fastForward(seekTime: number = 30 * 1000) {
    this.centerText = ">> 30"
    this.centerTextShow = true
    mIjkMediaPlayer?.seekTo((mIjkMediaPlayer.getCurrentPosition() + seekTime).toString())
  }

  backForward(seekTime: number = 15 * 1000) {
    this.centerText = "<< 15"
    this.centerTextShow = true
    mIjkMediaPlayer?.seekTo((mIjkMediaPlayer.getCurrentPosition() - seekTime).toString())
  }

  // 上一个按钮状态切换
  changeLastButtonStatue() {
    Logger.info("showLastButton", this.videoType, this.mCurrentIndex + "")
    // 类型正确
    const typeOk = this.videoType === 'list'
    // 当前播放集数大于0
    const indexOk = this.mCurrentIndex > 0
    // 当前集数不是第一个
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const notFirstOk = currentIndex > 0
    this.mCanLast = !!(typeOk && indexOk && notFirstOk)
  }

  // 下一集按钮状态切换
  changeNextButtonStatue() {
    Logger.info("showNextButton", this.videoType, this.mCurrentIndex + "")
    // 类型正确
    const typeOk = this.videoType === 'list'
    // 当前播放集数大于0
    const indexOk = this.mCurrentIndex > 0
    // 当前集数不是最后一个
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const episodeListLength = this.mEpisodeList?.length || 0
    const notLastOk = currentIndex > -1 && currentIndex < episodeListLength - 1
    this.mCanNext = !!(typeOk && indexOk && notLastOk)
  }

  // 执行上一个
  lastEpisode() {
    // 根据this.mCurrentIndex找到上一个集数
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    if (currentIndex >= 0 && currentIndex > 0) {
      this.mCurrentIndex = (this.mEpisodeList && this.mEpisodeList[currentIndex - 1].IndexNumber) || 0
    } else {
      UiUtils.toast("已经是第一集")
    }
  }

  // 执行下一个
  nextEpisode() {
    // 根据this.mCurrentIndex找到下一个集数
    const currentIndex = this.mEpisodeList?.findIndex(ele => ele.IndexNumber === this.mCurrentIndex) || 0
    const episodeListLength = this.mEpisodeList?.length || 0
    if (currentIndex >= 0 && currentIndex < episodeListLength - 1) {
      this.mCurrentIndex = (this.mEpisodeList && this.mEpisodeList[currentIndex + 1].IndexNumber) || 0
    } else {
      UiUtils.toast("已经是最后一集")
    }
  }

  //控制条
  @Builder
  controlPanelView() {
    RelativeContainer() {
      // 底部控制条
      Stack() {
        Column()
          .width("90%")
          .height("100%")
          .backgroundColor($r('app.color.background_dark'))
          .opacity(0.6)
          .borderRadius("10vp")
        Column() {
          Row() {
            Row() {
              Image($r('app.media.ic_player_fast_rewind'))
                .controlLeftImageStyle()
                .onClick(() => this.backForward())
              if (this.mCanLast) {
                Image($r('app.media.ic_player_last'))
                  .controlLeftImageStyle()
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.lastEpisode()
                  })
              }
              if (this.CONTROL_PlayStatus === PlayStatus.PLAY) {
                Image($r('app.media.ic_player_pause'))
                  .controlLeftImageStyle()
                  .onClick(() => this.pause())
              } else {
                Image($r('app.media.ic_player_play'))
                  .controlLeftImageStyle()
                  .onClick(() => this.startPlayOrResumePlay())
              }
              if (this.mCanNext) {
                Image($r('app.media.ic_player_next'))
                  .controlLeftImageStyle()
                  .clickEffect({
                    scale: 0.5,
                    level: ClickEffectLevel.LIGHT
                  })
                  .onClick(() => {
                    this.nextEpisode()
                  })
              }
              Image($r('app.media.ic_player_fast_forward'))
                .controlLeftImageStyle()
                .onClick(() => this.fastForward())
            }

            Row() {
              Text(this.speed.replace("f", "x"))
                .fontSize(15)
                .margin({ right: 30 })
                .clickEffect({
                  scale: 0.5,
                  level: ClickEffectLevel.LIGHT
                })
                .fontColor($r('app.color.text_light'))
                .bindMenu([
                  {
                    value: '1x',
                    action: () => {
                      this.speed = '1f'
                    }
                  },
                  {
                    value: '1.25x',
                    action: () => {
                      this.speed = '1.25f'
                    }
                  },
                  {
                    value: '1.5x',
                    action: () => {
                      this.speed = '1.5f'
                    }
                  },
                  {
                    value: '2x',
                    action: () => {
                      this.speed = '2f'
                    }
                  }
                ])
              Image($r('app.media.ic_screen_switch'))
                .controlRightImageStyle()
                .margin({ right: 0 })
                .onClick(() => {
                  this.changeScreenMode()
                })
            }
            .alignItems(VerticalAlign.Center)
            .justifyContent(FlexAlign.End)
            .layoutWeight(1)
          }
          .width("100%")
          .padding({ left: "10vp", right: "10vp" })
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: 5 })

          Row() {
            Text(StringUtil.number2time(this.currentTime))
              .fontSize("10vp")
              .fontColor($r("app.color.text_light"))
            Slider({
              value: this.currentTime,
              min: 0,
              max: this.totalTime || 100,
              style: SliderStyle.OutSet
            })
              .blockColor('#191970')
              .trackColor('#ADD8E6')
              .selectedColor('#4169E1')
              .stepColor($r('app.color.main'))
              .stepSize(1)
              .showTips(false)
              .layoutWeight(1)
              .onChange((value: number, mode: SliderChangeMode) => {
                if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) { // 滑动结束与点击
                  mIjkMediaPlayer.seekTo(value + "")
                  this.centerTextShow = false
                } else if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) {
                  this.centerTextShow = true
                  this.centerText = StringUtil.number2time(value)
                  this.refreshControlPanelCountDownTime()
                }
              })
            Text(StringUtil.number2time(this.totalTime))
              .fontSize("10vp")
              .fontColor($r("app.color.text_light"))
          }
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Center)
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .padding({ left: "20vp", right: "20vp" })
        .width("90%")
        .height("100%")
      }
      .alignRules({
        'bottom': { 'anchor': '__container__', 'align': VerticalAlign.Bottom },
      })
      .height("100vp")
      .width("100%")
      .margin({ bottom: "50vp" })

      // 返回按钮
      Row() {
        SymbolGlyph($r('sys.symbol.arrow_left'))
          .fontSize(20)
          .fontColor([$r('app.color.text_light')])
          .width(20)
          .height(20)
          .clickEffect({
            scale: 0.5,
            level: ClickEffectLevel.LIGHT
          })
          .onClick(() => {
            this.navPathStack?.pop()
          })
        Column() {
          Text(this.itemName)
            .width("70%")
            .fontSize(13)
            .fontColor($r('app.color.text_light'))
            .margin({ left: 10 })
          if (this.subName) {
            Text(this.subName)
              .width("70%")
              .fontSize(11)
              .fontColor($r('app.color.text_tip'))
              .margin({ left: 10, top: 3 })
          }
        }
      }
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start },
      })
      .padding({ left: 30, top: 40 })

      // 屏幕中间的提示
      if (this.centerTextShow) {
        Column() {
          Text(this.centerText)
            .fontSize(24)
            .fontColor($r('app.color.text_light'))
        }
        .height('auto')
        .width('auto')
        .padding({
          left: 20,
          right: 20,
          top: 10,
          bottom: 10
        })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .borderRadius(10)
        .backgroundColor($r('app.color.background_dark'))
        .opacity(0.6)
        .alignRules({
          'top': { 'anchor': '__container__', 'align': VerticalAlign.Center },
          'left': { 'anchor': '__container__', 'align': HorizontalAlign.Center },
        })
      }

      // 实时网速
      Row() {
        SymbolGlyph($r('sys.symbol.network_acceleration'))
          .fontSize(10)
          .fontColor([$r('app.color.text_light')])
        Text(this.currentNetDxSpeed)
          .fontSize("10vp")
          .fontColor($r("app.color.text_light"))
          .margin({ left: 3 })
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .padding({ right: 30, top: 40 })
      .alignRules({
        'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
        'right': { 'anchor': '__container__', 'align': HorizontalAlign.End },
      })
    }.width("100%").height("100%")
    .onClick(() => {
      this.showAndRefreshControlPanel()
    })
  }

  build() {
    NavDestination() {
      Stack() {
        XComponent({
          id: 'xcomponentId',
          type: 'surface',
          libraryname: 'ijkplayer_napi',
          controller: this.xComController
        }).onLoad((event?: object) => {
          this.surfaceID = this.xComController.getXComponentSurfaceId()
          if (!!event) {
            this.mContext = event
          }
        })
          .width("100%")
          .aspectRatio(this.aspRatio)
          .onClick(() => {
            Logger.info("click player");
            this.showAndRefreshControlPanel()
          })
        Stack()
          .width("100%")
          .height("100%")
          .onClick(() => {
            Logger.info("click player 22");
            this.showAndRefreshControlPanel()
          })
        if (this.showControlPanel) {
          this.controlPanelView()
        }
      }
      .width("100%")
      .height("100%")
      .backgroundColor($r('app.color.background_dark'))
    }
    .hideTitleBar(true)
    .onShown(() => {
      this.setOrientation(this.screenMode);
    })
    .onWillAppear(() => {
      this.initWindowEvent()
      this.preferencesManager = new PreferencesManager(getContext())
      if (this.preferencesManager?.has("playSpeed")) {
        this.speed = this.preferencesManager?.get("playSpeed", "1f") as string
      }
    })
    .onAppear(() => {
      this.source = this.param.source || ''
      if (this.source !== 'onlyPlay') {
        this.init()
      } else {
        this.playOnly()
      }
    })
    .onWillDisappear(() => {
      this.stopReportProgress()
      this.doReportStop()
      this.hideLoadingWithSpeed()
      // 销毁播放器
      if (this.avPlayer) {
        this.avPlayer.release()
      }
      if (this.playerType === 'ijkPlayer') {
        this.stop()
      }
    })
    .onDisAppear(() => {
      this.destroyWindowEvent()
    })
  }
}

@Extend(Image)
function controlLeftImageStyle() {
  .height(15)
  .objectFit(ImageFit.Cover)
  .margin({ right: 30 })
  .clickEffect({
    scale: 0.5,
    level: ClickEffectLevel.LIGHT
  })
}

@Extend(Image)
function controlRightImageStyle() {
  .height(15)
  .objectFit(ImageFit.Cover)
  .margin({ right: 30 })
  .clickEffect({
    scale: 0.5,
    level: ClickEffectLevel.LIGHT
  })
}
