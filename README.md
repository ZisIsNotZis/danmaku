<p align="right">English | <a href="README.zh-CN.md">简体中文</a></p>

<p align="center"><img src="assets/logo.svg" width="112" height="112" alt="danmaku logo"></p>

<h1 align="center">danmaku</h1>

Scroll click-through comments over a Linux X11 desktop. Show one message, play a JSON timeline or embed the engine in Python.

[![X11 checks](https://github.com/ZisIsNotZis/danmaku/actions/workflows/check.yml/badge.svg)](https://github.com/ZisIsNotZis/danmaku/actions/workflows/check.yml) · [v1.0.0](https://github.com/ZisIsNotZis/danmaku/releases/tag/v1.0.0) · [Changelog](CHANGELOG.md) · [Issues](https://github.com/ZisIsNotZis/danmaku/issues) · [Security](SECURITY.md)

![Storm demo over a real X11 desktop](storm_t16.png)

<p align="center"><i>Storm demo at t=16&nbsp;s on a 2560×1440 desktop. The whole layer is click-through, so the
terminals underneath keep working.</i></p>

## Quick start

Use a Linux **X11** session with a window manager. The verified combination
was Xvfb, Openbox and `xcompmgr -n`. For Debian/Ubuntu, install the following
packages if missing (this changes system packages):

```bash
sudo apt install git python3-pyqt5 fonts-noto-cjk xcompmgr libx11-6 libxext6
```

Run the next steps in that X11 session with its `DISPLAY` already set. If
`xcompmgr -n` is already running there, skip starting it again. Otherwise, in a
session **without another compositor**, start it in a separate terminal and
leave it running:

```bash
xcompmgr -n
```

This enables compositing for the whole X11 display; don't replace a running
compositor just to try the demo. Stop the instance you started with Ctrl+C
when done. If you use Xvfb, view or capture that virtual display separately;
the overlay will not appear on your host desktop.

Alternatively, extract the [v1.0.0 source bundle](https://github.com/ZisIsNotZis/danmaku/releases/download/v1.0.0/danmaku-1.0.0.tar.gz), enter its directory and skip the clone and cd lines. Open dashboard.html locally for the Chinese project dashboard.

```bash
git clone --branch v1.0.0 --depth 1 https://github.com/ZisIsNotZis/danmaku.git
cd danmaku
QT_QPA_PLATFORM=xcb python3 danmaku.py "前方高能！" --duration 6 --font-size 48 --vertical 0.5
```

One white, black-outlined Chinese comment crosses the primary screen from
right to left, around mid-height. The demo prints an X11 window ID, then closes
its overlay and exits after about six seconds; it does not save comments or
captures. The default font is `Noto Sans CJK SC`; use `--font FAMILY` to choose
another installed font with the needed glyphs.

In the isolated configuration, the one-comment demo was observed to render
and exit. A separate engine check covered transparency, stacking above a
normal window and one left click through the text. `xcompmgr -a` did not pass
that transparency check. Wayland (including Xwayland) and other window manager
or compositor combinations are not covered by this acceptance.

## What it can do now

- **One comment on demand.** `danmaku.py` takes the text, font, point size,
  crossing time and vertical position as arguments.
- **Timed feeds.** `danmaku_engine.py script timeline_test.json` plays a JSON
  timeline in real time; entries can be small or large, white or colored.
- **An embeddable engine.** `Engine.push(text, color, size)` is the API, and
  `danmaku_engine.py daemon` keeps the engine alive for code that hosts it.
- **Tight lanes.** Comments enter the topmost lane that can take them without
  overlap in the motion model.
- **Large comments.** A large comment occupies two lanes (falling back to small
  when no band is free), so it never collides with the line below.
- **Click-through by design.** Qt's `WindowTransparentForInput` plus a raw
  X11 input-shape fallback.
- **A storm demo.** `danmaku_storm.py` floods the screen at ~15 comments/s on
  one fullscreen window — the reference model the engine was compared against.
- **Reproducible captures.** Three scripts launch a demo and
  grab frames with `ffmpeg`; `verify_engine.sh` also samples engine CPU time from
  `/proc`.

## Architecture

The engine avoids the usual fullscreen repaint. The obvious version — one
translucent ARGB window redrawn at 60 fps — spends every frame clearing and
painting the whole screen. Here each comment is rasterized **once** into its own
tiny pixmap-backed window; the timer only moves those windows, which X11 turns
into `XMoveWindow` requests. No re-rasterization, no per-frame text layout.

Two rules keep the lanes clean:

- Every comment crosses the screen in the same fixed lifetime `T`, so speed
  grows with width: `speed = (W + w) / T`.
- A lane admits a new comment only when
  `delta >= T * max(w_new, w_last) / (W + max(w_new, w_last))`. Width includes
  outline and padding. Add 2 ms of slack. The minimum gap occurs at entry
  for a wider leader and at leader exit for a wider follower.

`danmaku.py` and `danmaku_storm.py` use the same click-through mechanism: an
empty X11 input shape, set through Qt and re-applied with
`XShapeCombineRectangles` as a fallback.

| File | Role |
| --- | --- |
| `danmaku.py` | One-shot overlay; the smallest complete example. |
| `danmaku_engine.py` | Lane allocation, large comments, pixmap windows, timeline player and daemon. |
| `danmaku_storm.py` | High-density storm on one fullscreen window. |
| `timeline_test.json` | Sample feed: small, large, colored and burst comments. |
| `verify_*.sh` | Launch, inspect and capture each demo. |
| `assets/logo.svg` | The mark above. |
| `docs/project-status.md` | Milestone evidence, design decisions and boundaries. |

## How to develop

With PyQt5 installed, run `python3 -m unittest test_engine` to check lanes, movement and expiry offscreen.

```bash
python3 danmaku.py                    # one-shot overlay
python3 danmaku_engine.py script timeline_test.json --duration 30
python3 danmaku_engine.py daemon      # engine alive for embedding code
python3 danmaku_storm.py              # ~15 comments/s for 30 s
```

To inspect and capture:

```bash
./verify_flight.sh    # -> shot_t2.png, shot_t5.png
./verify_engine.sh    # -> eng_t6.png, eng_t20.png, CPU samples
./verify_storm.sh     # -> storm_t6.png, storm_t16.png, storm_t26.png
```

Install `ffmpeg`, `xwininfo` and `xdpyinfo`. Set `DISPLAY` and optionally `PYTHON`.
Use an isolated session because captures include the entire desktop. Each run
prints a fresh temporary directory for images and logs. Times are approximate.
Inspect the frames visually and separately test clicks on an underlying window.

The X11 input-shape calls mean the overlay is X11-only; it does not run on
Wayland or other display servers.

## How to contribute

Small fixes and portability patches are welcome; see
[`CONTRIBUTING.md`](CONTRIBUTING.md). Keep changes X11-native, keep the runtime
dependency list at PyQt5, and run the relevant verification script before
opening a pull request. The project is licensed under AGPL-3.0.

## Roadmap

### Implemented

- One-shot overlay with text, font, size, duration and position options.
- Engine v2: per-comment pixmap windows, tight lane packing, two-lane large
  comments, timeline playback and a daemon API.
- Storm reference model on a single fullscreen window.
- Click-through via Qt plus the raw X11 shape fallback.
- Verification scripts and committed captures for all three demos.

### Planned

Nothing. This is a closed milestone (2026-09-29), kept complete and working
rather than actively developed. The AI/roast overlay that once lived here moved
to [Backseat](https://github.com/ZisIsNotZis/backseat); no AI code remains.

### Future vision

If someone picks the project up, the meaningful next step is Wayland through
`wlr-layer-shell`, which would replace the X11 shape calls rather than wrap
them. A thin feed adapter — JSON lines over stdin or a local socket — would make
the daemon useful without embedding Python. Neither is planned or promised here;
the current engine is complete for what it set out to do.

## License

[GNU AGPL v3](LICENSE.md), © 2026 ZisIsNotZis.
