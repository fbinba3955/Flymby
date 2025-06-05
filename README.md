# Flymby

## 项目概述

Flymby 是一款基于鸿蒙系统（HarmonyOS）开发的多媒体服务器客户端应用。它主要为用户提供 Emby 媒体服务器的完整连接、管理和内容播放功能，同时规划支持 AudioBookShelf 等其他媒体服务器，为用户提供统一的媒体播放体验。

## 应用截图

<table>
  <tr>
    <td><img src="screenshots/screenshot1.jpg" width="200" alt="主页"/></td>
    <td><img src="screenshots/screenshot2.jpg" width="200" alt="媒体库"/></td>
    <td><img src="screenshots/screenshot3.jpg" width="200" alt="影片详情"/></td>
    <td><img src="screenshots/screenshot4.jpg" width="200" alt="播放"/></td>
  </tr>
  <tr>
    <td align="center">主页</td>
    <td align="center">媒体库</td>
    <td align="center">影片详情</td>
    <td align="center">播放</td>
  </tr>
</table>

## 主要功能

### 视频服务器支持
- **Emby 服务器管理**: 连接和管理多个 Emby 媒体服务器
- **媒体播放**: 支持音频和视频内容的流媒体播放
- **多播放器支持**: 集成 wlmedia 和 ijkplayer 播放引擎
- **播放记录**: 支持播放进度记录和断点续播
- **字幕支持**: 支持多格式字幕文件

### 音频服务器支持（规划中）
- **AudioBookShelf 集成**: 规划支持 AudioBookShelf 有声书服务器

### 通用功能
- **收藏管理**: 管理和访问您收藏的媒体内容
- **搜索功能**: 快速查找媒体内容
- **个性化设置**: 自定义应用显示模式和用户偏好
- **自适应布局**: 支持手机、平板和二合一设备的横竖屏布局
- **隐私保护**: 严格遵守隐私保护规范

## 技术构成

- **开发语言**: HarmonyOS/ArkTS
- **UI框架**: ArkUI
- **主要依赖**:
  - @ohos/pulltorefresh - 下拉刷新组件
  - @ohos/ijkplayer - 媒体播放器
  - @hzw/zrouter - 路由管理
  - @pura/harmony-utils - 工具库
  - @pura/harmony-dialog - 对话框组件
  - libwlmedia - 本地媒体播放库

## 安装要求

- 鸿蒙系统设备 (手机、平板或二合一设备)
- 鸿蒙系统版本: 兼容最新版本
- Emby 媒体服务器 (版本 4.0 及以上)
- AudioBookShelf 服务器 (可选，规划支持)

## 项目结构

```
flymby/
├── AppScope/                # 应用级配置
├── common/                  # 通用组件和工具
├── lib/                     # 第三方库文件
├── products/
│   └── main/
│       └── src/
│           └── main/
│               ├── ets/
│               │   ├── api/              # API接口
│               │   │   └── emby/         # Emby API封装
│               │   ├── constants/        # 常量定义
│               │   ├── controller/       # 控制器
│               │   ├── mainability/      # 主能力
│               │   ├── pages/            # 页面
│               │   │   ├── home/         # 首页相关
│               │   │   ├── player/       # 播放器相关
│               │   │   ├── search/       # 搜索功能
│               │   │   ├── setting/      # 设置页面
│               │   │   ├── add-server/   # 添加服务器
│               │   │   ├── collection/   # 收藏管理
│               │   │   ├── audiobookshelf/ # AudioBookShelf功能（规划中）
│               │   │   └── webview/      # Web视图页面
│               │   ├── styles/           # 样式定义
│               │   ├── utils/            # 工具类
│               │   ├── view/             # 视图组件
│               │   └── viewmodel/        # 视图模型
│               └── resources/            # 资源文件
└── build/                   # 构建输出
```

## 使用说明

1. **首次使用**:
   - 启动应用后，需要同意隐私政策
   - 添加媒体服务器

2. **添加 Emby 服务器**:
   - 进入"服务"标签页
   - 点击右上角"+"按钮
   - 选择 Emby 服务器类型
   - 输入服务器地址、端口、用户名和密码
   - 测试连接并保存

3. **浏览和播放内容**:
   - 在首页浏览可用媒体内容
   - 支持按分类、最新更新、播放记录等方式浏览
   - 点击内容项目进行播放
   - 使用内置播放器控制播放进度、音量、字幕等

4. **播放功能**:
   - 支持视频和音频内容播放
   - 自动记录播放进度，支持断点续播
   - 支持字幕文件加载和显示
   - 支持播放队列管理

5. **设置**:
   - 调整应用显示模式（明/暗主题）
   - 配置播放器相关设置
   - 管理服务器列表

## 支持的服务器类型

### 当前支持
- **Emby**: 完整功能支持，包括视频/音频播放、用户认证、媒体管理等

### 规划支持
- **AudioBookShelf**: 有声书服务器支持（开发中）

## 版本信息

当前版本: 1.1.1

## 隐私政策

Flymby 重视用户隐私保护，严格遵守相关法律法规，保护用户个人信息安全。如有隐私相关问题，请通过电子邮件联系: freedomnanjing@gmail.com

## 开发者

YAII 

## 特别鸣谢
[wlmedia](https://github.com/ywl5320/wlmedia) 赞助本项目的播放器功能。
