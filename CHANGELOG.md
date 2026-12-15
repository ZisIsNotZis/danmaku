# Changelog

## v1.0.0 · 2026-12-15

First tagged source release of the Linux/X11 demos and timeline engine.

- Include outline and padding when deciding whether another comment fits.
- Start each window at the entry edge and flush its X11 input region request.
- Save verification captures and logs in a separate directory per run.
  Set DISPLAY explicitly. Scripts no longer stop other demos or replace
  tracked examples. CPU samples use elapsed time and the system tick rate.
- Add offscreen regression tests, an X11 smoke check and an offline
  [Chinese dashboard](dashboard.html). Open it after extracting the archive.

See the [quick start](README.md#quick-start) and [verification scope](docs/project-status.md).
