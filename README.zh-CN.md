<p align="right"><a href="README.md">English</a> | 简体中文</p>

<p align="center"><img src="assets/logo.svg" width="112" height="112" alt="danmaku 标志"></p>

<h1 align="center">danmaku</h1>

在 Linux X11 桌面上播放点击穿透的浮动评论。支持单条文字、JSON 时间轴与 Python 嵌入。

[![X11 checks](https://github.com/ZisIsNotZis/danmaku/actions/workflows/check.yml/badge.svg)](https://github.com/ZisIsNotZis/danmaku/actions/workflows/check.yml) · [v1.0.0](https://github.com/ZisIsNotZis/danmaku/releases/tag/v1.0.0) · [Changelog](CHANGELOG.md) · [Issues](https://github.com/ZisIsNotZis/danmaku/issues) · [Security](SECURITY.md)

![真实 X11 桌面上的弹幕风暴](storm_t16.png)

<p align="center"><i>第 16 秒的风暴演示（2560×1440 桌面）。整层弹幕是一个点击穿透的全屏窗口，
底下的终端仍可正常操作。</i></p>

## 快速开始

使用带窗口管理器的 Linux **X11** 会话。已验证的组合是 Xvfb、Openbox 和
`xcompmgr -n`。Debian/Ubuntu 上如缺依赖，可安装以下软件包（会改动系统软件包）：

```bash
sudo apt install git python3-pyqt5 fonts-noto-cjk xcompmgr libx11-6 libxext6
```

在已设好 `DISPLAY` 的该 X11 会话中执行以下步骤。如果该会话已经在运行
`xcompmgr -n`，不用再启动。否则，仅在**没有其他合成器**的会话中另开终端运行：

```bash
xcompmgr -n
```

它会为整个 X11 显示启用合成；不要为了试用而替换正在运行的合成器。
试完后可用 Ctrl+C 停止自己启动的实例。使用 Xvfb 时，需另行查看或抓取该虚拟显示；
浮层不会出现在宿主桌面上。

也可下载 [v1.0.0 源码包](https://github.com/ZisIsNotZis/danmaku/releases/download/v1.0.0/danmaku-1.0.0.tar.gz)，解压并进入目录，跳过下面的 git clone 和 cd。用浏览器打开解压目录中的 dashboard.html 可离线查看项目看板。

```bash
git clone --branch v1.0.0 --depth 1 https://github.com/ZisIsNotZis/danmaku.git
cd danmaku
QT_QPA_PLATFORM=xcb python3 danmaku.py "前方高能！" --duration 6 --font-size 48 --vertical 0.5
```

一条黑色描边的白字弹幕在主屏幕中部从右向左划过。程序会打印 X11 窗口 ID，
约六秒后关闭浮层并退出，不保存评论或截图。默认字体为 `Noto Sans CJK SC`；
可以用 `--font FAMILY` 选择已安装且包含所需字形的字体。

隔离会话中已观察到单条弹幕正常显示和退出。另一次引擎检查验证了透明、覆盖在普通窗口
上方，以及在文字处单点左键穿透。`xcompmgr -a` 未通过该透明度检查。
验收不涵盖 Wayland（含 Xwayland）或其他窗口管理器、合成器组合。

## 现在能做什么

- **按需放出一条弹幕。** `danmaku.py` 接受文字、字体、字号、横穿时长和垂直位置。
- **按时间轴播放。** `danmaku_engine.py script timeline_test.json` 实时播放 JSON
  时间轴，条目可以是小字或大字，可以是白色或彩色。
- **嵌入自己的程序。** `Engine.push(text, color, size)` 是对外接口；
  `danmaku_engine.py daemon` 让引擎常驻，供宿主代码调用。
- **紧贴排布。** 弹幕进入最靠上、且不会追尾的那条轨道。
- **大字弹幕。** 大字占用两条轨道（没有空位时退回小字），不会压到下一行。
- **点击穿透。** Qt 的 `WindowTransparentForInput` 加一层原生 X11
  输入区域兜底。
- **弹幕风暴。** `danmaku_storm.py` 在一块全屏窗口上以约每秒 15 条的速度铺满屏幕，
  这是引擎开发时用来对照的参考模型。
- **可复现的截图。** 三个脚本负责启动演示并用 `ffmpeg` 抓帧，其中
  `verify_engine.sh` 还会从 `/proc` 采样引擎的 CPU 时间。

## 架构

引擎绕开了常见的全屏重绘。最直观的做法——一块半透明 ARGB 全屏窗口，每秒重绘
60 次——每一帧都要清屏并重画整块屏幕。这里每条弹幕只**栅格化一次**，放进自己的
小 pixmap 窗口；定时器只移动这些窗口，X11 侧就是一条 `XMoveWindow` 请求，既不重绘
文字，也不重新排版。

两条规则保证轨道干净：

- 每条弹幕都用固定的存活时间 `T` 横穿全屏，所以宽度越长速度越快：
  `speed = (W + w) / T`。
- 轨道要求
  `delta >= T * max(w_new, w_last) / (W + max(w_new, w_last))`
  成立，并再留 2 毫秒余量。宽度包含描边与留白。前条较宽时入场最紧，后条较宽时前条离场最紧。

`danmaku.py` 与 `danmaku_storm.py` 使用同一套点击穿透机制：让 X11 输入区域为空，
先通过 Qt 设置，再用 `XShapeCombineRectangles` 兜底。

| 文件 | 作用 |
| --- | --- |
| `danmaku.py` | 单条弹幕浮层，也是最小的完整示例。 |
| `danmaku_engine.py` | 轨道分配、大字弹幕、pixmap 窗口、时间轴播放与常驻模式。 |
| `danmaku_storm.py` | 单块全屏窗口上的高密度风暴。 |
| `timeline_test.json` | 示例时间轴：小字、大字、彩色和连发弹幕。 |
| `verify_*.sh` | 启动、检查并截图各自的演示。 |
| `assets/logo.svg` | 上方标志。 |
| `docs/project-status.md` | 里程碑证据、设计取舍与边界。 |

## 如何开发

安装 PyQt5 后，运行 `python3 -m unittest test_engine` 离线检查轨道分配、移动和离场。

```bash
python3 danmaku.py                    # 单条弹幕浮层
python3 danmaku_engine.py script timeline_test.json --duration 30
python3 danmaku_engine.py daemon      # 引擎常驻，供嵌入代码调用
python3 danmaku_storm.py              # 30 秒内约每秒 15 条
```

检查并截图：

```bash
./verify_flight.sh    # -> shot_t2.png, shot_t5.png
./verify_engine.sh    # -> eng_t6.png, eng_t20.png，以及 CPU 采样
./verify_storm.sh     # -> storm_t6.png, storm_t16.png, storm_t26.png
```

脚本需要 `ffmpeg`、`xwininfo` 和 `xdpyinfo`。请设置 `DISPLAY`，按需设置 `PYTHON`。
脚本会截取整个桌面，请使用隔离会话。每次运行会打印独立临时目录，内含截图和日志。
截图时间为近似值。请目视检查内容，另行点击底层窗口验证穿透。

点击穿透依赖 X11 输入区域，因此这个浮层只支持 X11，不能在 Wayland 或其他显示
服务器上运行。

## 如何贡献

欢迎小修复和可移植性补丁，见 [`CONTRIBUTING.md`](CONTRIBUTING.md)。请保持 X11
原生实现，运行时依赖只保留 PyQt5，并在提交 PR 前运行相关的验证脚本。项目使用
AGPL-3.0 许可。

## 路线图

### 已实现

- 单条弹幕浮层，支持文字、字体、字号、时长和位置参数。
- 引擎 v2：每条弹幕一个 pixmap 窗口、紧贴排布、双轨道大字、时间轴播放与常驻接口。
- 单块全屏窗口上的风暴参考模型。
- Qt 加原生 X11 输入区域的点击穿透。
- 三个演示的验证脚本与已提交截图。

### 计划中

没有。这是一个已完结的里程碑（2026-09-29），以完整可用的状态保留，不再持续开发。
曾在这里的 AI 吐槽浮层已移至
[Backseat](https://github.com/ZisIsNotZis/backseat)，本仓库不再包含 AI 代码。

### 未来设想

如果后来有人接手，真正有意义的下一步是用 `wlr-layer-shell` 支持 Wayland——那是替换
X11 输入区域的实现，而不是在它外面再包一层。另一个方向是给常驻模式加一个轻量的
输入适配器（标准输入或本地套接字上的 JSON 行），这样不嵌入 Python 也能喂弹幕。
这两项都没有排期，也不构成承诺；以它原本的目标衡量，现在的引擎已经完整。

## 许可证

[GNU AGPL v3](LICENSE.md)，© 2026 ZisIsNotZis。
