import { EpisodeDetailResponse,
  MediaSource,
  MediaStream } from '../../../../../viewmodel/response/EpisodeDetailResponse';
import StringUtil from '../../../../../utils/StringUtil';

@Component
export struct MediaInfoComponent {
  @Prop mEpisodeDetail: EpisodeDetailResponse | undefined;
  @Prop mediaStreamIndex: number = 0; // 当前选中的媒体流索引

  build() {
    Column() {
      this.MediaInfo()
      this.MediaFormat()
    }
    .width("100%")
    .alignItems(HorizontalAlign.Start)
  }

  getCurrentMediaStreams(): MediaStream[] {
    const mediaSources = this.mEpisodeDetail?.MediaSources || [];
    const mediaSource = mediaSources[this.mediaStreamIndex];
    return mediaSource?.MediaStreams || [];
  }

  getCurrentVideoInfo(): MediaSource {
    const mediaSources = this.mEpisodeDetail?.MediaSources || [];
    const mediaSource = mediaSources[this.mediaStreamIndex];
    return mediaSource || {} as MediaSource
  }

  @Builder
  MediaInfo() {
    // 媒体信息
    if (this.getCurrentVideoInfo() && this.getCurrentVideoInfo().Container) {
      Column() {
        Row() {
          Text($r('app.string.media_info'))
            .fontSize("16fp")
            .fontColor($r('app.color.text_main'))
            .fontWeight(800);
        }.width("100%")
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Start)
        .padding({ top: "10vp", bottom: "5vp" });

        Row() {
          Text(this.getCurrentVideoInfo().Container || '未知格式')
            .normalText()
            .fontSize("12fp")
            .margin({ right: "10vp" });
          Text(StringUtil.formatSize(this.getCurrentVideoInfo().Size || 0))
            .normalText()
            .fontSize("12fp")
            .margin({ right: "10vp" });
        };

        Text(this.getCurrentVideoInfo().Path)
          .normalText()
          .fontSize("12fp")
          .margin({ right: "10vp", top: "5vp" });
      }.width("100%")
      .margin({ top: "10vp" })
      .alignItems(HorizontalAlign.Start);
    }
  }

  @Builder
  MediaFormat() {
    Scroll() {
      // 媒体格式
      Row() {
        if (this.getCurrentMediaStreams() && this.getCurrentMediaStreams().length > 0) {
          ForEach(this.mEpisodeDetail?.MediaStreams?.filter(e => {
            return e.Type === 'Video' || e.Type === 'Audio' || e.Type === 'Subtitle'
          }), (stream: MediaStream) => {
            Column() {
              if (stream.Type === 'Video') {
                SymbolGlyph($r('sys.symbol.leica_effect_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'Audio') {
                SymbolGlyph($r('sys.symbol.headphones_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'EmbeddedImage') {
                SymbolGlyph($r('sys.symbol.info_circle_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              } else if (stream.Type === 'Subtitle') {
                SymbolGlyph($r('sys.symbol.textformat_size_square_fill'))
                  .fontSize("16fp")
                  .fontColor([$r('app.color.main')])
                  .margin({ bottom: "5vp" })
              }
              // 通用部分信息
              Text("type: " + stream.Type)
                .MediaFormatText()
              // Codec
              Text("Codec: " + stream.Codec)
                .MediaFormatText()
              // Video类型专有信息
              if (stream.Type === 'Video') { // 视频
                Text("Width: " + stream.Width)
                  .MediaFormatText()
                Text("Height: " + stream.Height)
                  .MediaFormatText()
                Text("AspectRatio: " + stream.AspectRatio)
                  .MediaFormatText()
                Text("BitRate: " + StringUtil.formatSize(stream.BitRate))
                  .MediaFormatText()
                Text("AverageFrameRate: " + stream.AverageFrameRate)
                  .MediaFormatText()
                Text("RealFrameRate: " + stream.RealFrameRate)
                  .MediaFormatText()
                Text("Profile: " + stream.Profile)
                  .MediaFormatText()
                Text("VideoRange: " + stream.VideoRange)
                  .MediaFormatText()
                Text("IsInterlaced: " + stream.IsInterlaced)
                  .MediaFormatText()
                Text("IsDefault: " + stream.IsDefault)
                  .MediaFormatText()
                Text("IsForced: " + stream.IsForced)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + stream.IsHearingImpaired)
                  .MediaFormatText()
              } else if (stream.Type === 'Audio') { // 音频
                Text("Language: " + stream.Language)
                  .MediaFormatText()
                Text("ChannelLayout: " + stream.ChannelLayout)
                  .MediaFormatText()
                Text("BitRate: " + StringUtil.formatSize(stream.BitRate))
                  .MediaFormatText()
                Text("Channels: " + stream.Channels)
                  .MediaFormatText()
                Text("SampleRate: " + stream.SampleRate)
                  .MediaFormatText()
                Text("IsDefault: " + stream.IsDefault)
                  .MediaFormatText()
                Text("IsForced: " + stream.IsForced)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + stream.IsHearingImpaired)
                  .MediaFormatText()
                Text("Profile: " + stream.Profile)
                  .MediaFormatText()
                Text("Protocol: " + stream.Protocol)
                  .MediaFormatText()
              } else if (stream.Type === 'Subtitle') { // 字幕
                Text("Title: " + stream.Title)
                  .MediaFormatText()
                Text("DisplayTitle: " + stream.DisplayTitle)
                  .MediaFormatText()
                Text("DisplayLanguage: " + stream.DisplayLanguage)
                  .MediaFormatText()
                Text("IsHearingImpaired: " + String(stream.IsHearingImpaired))
                  .MediaFormatText()
                Text("IsDefault: " + String(stream.IsDefault))
                  .MediaFormatText()
                Text("IsForced: " + String(stream.IsForced))
                  .MediaFormatText()
                Text("Index: " + String(stream.Index))
                  .MediaFormatText()
                Text("IsExternal: " + String(stream.IsExternal))
                  .MediaFormatText()
                Text("SupportsExternalStream: " + String(stream.SupportsExternalStream))
                  .MediaFormatText()
                Text("Protocol: " + stream.Protocol)
                  .MediaFormatText()
              }
            }
            .borderRadius(10)
            .backgroundColor($r('app.color.background_main_3'))
            .padding(10)
            .margin({ right: "10vp" })
            .alignItems(HorizontalAlign.Start)
          })
        }
      }
      .margin({ top: 10 })
      .alignItems(VerticalAlign.Top)
    }.scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
  }
}

@Extend(Text)
function MediaFormatText() {
  // DisplayTitle
  .fontSize("10fp")
  .margin({ bottom: "3vp" })
}

@Extend(Text)
function normalText() {
  .fontColor($r('app.color.text_main'))
  .fontSize("14vp")
}
