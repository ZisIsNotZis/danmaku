# Completed: small X11 danmaku engine

Accepted on **2026-12-05** as a small Linux/X11 project, not a cross-platform desktop app. The source checkout is the distribution; start with the [quick start](README.md#quick-start) or [简体中文](README.zh-CN.md#快速开始).

## Try one comment

With PyQt5, `Noto Sans CJK SC` and a suitable X11 session already set up as described in the README:

```bash
QT_QPA_PLATFORM=xcb python3 danmaku.py "前方高能！" --duration 6 --font-size 48 --vertical 0.5
```

In an isolated Xvfb/Openbox session with `xcompmgr -n`, the one-shot demo showed the outlined Chinese text and exited on schedule. A separate check on the timeline engine in that configuration verified that the background showed through, the overlay stayed above a normal window, and a left click on one point of the text reached the window underneath. The minimal engine timeline was also checked without a display for comment start, movement and expiry; that is not a test of X11 window behavior.

## Public references and limits

- [Source of the one-shot demo](danmaku.py) and [engine timeline sample](timeline_test.json).
- [Project status and verification scripts](docs/project-status.md), and an [earlier storm capture](storm_t16.png). The storm capture illustrates a different demo, not this single-comment check.
- `xcompmgr -a` did not pass the transparency check. The results do not cover Wayland, Xwayland, other compositor or window-manager combinations, or every input case. For the subsequent source release and CI checks see the [changelog](CHANGELOG.md).
