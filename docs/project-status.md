# danmaku project status

## Classification

Closed experiment: a PyQt5 + X11 desktop danmaku (scrolling-comment) engine.

## Status

Closed as a milestone (2026-09-29). This is a small for-fun project; no further
development is planned. AI/roast overlay functionality was moved to
[Backseat](https://github.com/ZisIsNotZis/backseat) and removed from here.

## What the milestone contains

- [`../danmaku.py`](../danmaku.py) — one-shot overlay; text, font, duration and
  vertical position are CLI options.
- [`../danmaku_engine.py`](../danmaku_engine.py) — v2 engine with per-comment
  pixmap windows, lane allocation, two-lane large comments, a real-time JSON
  timeline player and a daemon exposing `Engine.push()`.
- [`../danmaku_storm.py`](../danmaku_storm.py) — high-density storm on one
  fullscreen window; the reference model the engine was measured against.
- [`../timeline_test.json`](../timeline_test.json) — sample feed exercising
  small, large, colored and burst comments.

## Evidence

- Verification scripts: `verify_flight.sh`, `verify_engine.sh`,
  `verify_storm.sh`, with captured frames (`eng_*.png`, `storm_*.png`). They
  save full desktop frames in a new temporary directory using
  `ffmpeg`; `verify_engine.sh` also samples engine CPU time from
  `/proc/<pid>/stat`.
- The original root-level captures were taken on a 2560×1440 X11 session and scaled to 1280 px wide
  by the scripts.
- See the README for X11, font, compositor and PyQt5 requirements.

## Decisions and rejected branches

- **Rejected: one fullscreen translucent window repainted at 60 fps.** It
  showed the right picture but cleared and redrew a 2560×1440 ARGB surface
  every frame, so the animation stuttered. It survives only as the storm demo,
  which exists to make that comparison visible.
- **Accepted: one tiny window per comment.** Each comment is rasterized once
  into a pixmap; the animation only calls `move()`. Frames cost a handful of
  X11 move requests instead of a fullscreen repaint.
- **Accepted: fixed lifetime, catch-up-aware lane rule.** Every comment crosses
  in the same time, so speed scales with width. A lane admits a new comment
  only when
  `delta >= T * max(w_new, w_last) / (W + max(w_new, w_last))`. Width includes padding. The tightest
  point is entry for a wider leader and leader exit for a wider follower.
  The implementation adds 2 ms of slack.
- **Accepted: two independent click-through mechanisms.** Qt's
  `WindowTransparentForInput` plus a raw `XShapeCombineRectangles` fallback.
  The fallback is cheap and covers Qt/the window manager not honoring the flag.
- **Rejected: binary packaging and a network daemon protocol.** They would add
  maintenance to a closed for-fun project; `push()` is in-process.

## Boundaries

The click-through window behavior is X11-specific and is not portable to
Wayland or other display servers. The [source release](../CHANGELOG.md) includes a CI smoke test. The
engine has no persistent feed source; the daemon is an embedding API, not a
socket server.

## Maintenance review · 2026-12-15

See the [dashboard](../dashboard.html) and [engine capture](../assets/review-engine.png).
On Xvfb at 1280×720 with xcompmgr -n and no window manager, all three
scripts exited successfully. The sample placed 18 comments, including
four large ones. A separate XTest left click at an opaque glyph pixel
reached the underlying Qt widget at (502, 215). This checks one point.

Run `python3 -m unittest test_engine` with PyQt5 for the offscreen lane
regression. Before the fix, both sizes could enter before the geometric
limit because the candidate width excluded the outline and padding.
Offscreen tests cannot verify X11 input routing.
