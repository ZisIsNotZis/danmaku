#!/bin/bash
# Shared by verify_{flight,storm,engine}.sh
set -eu
: "${DISPLAY:?Set DISPLAY to the X11 session you intend to capture}"
PYTHON=${PYTHON:-python3}
cd "$(dirname "${BASH_SOURCE[0]}")"
export QT_QPA_PLATFORM=xcb
SCREEN_SIZE=$(xdpyinfo | awk '/dimensions:/ {print $2; exit}')
[[ -n $SCREEN_SIZE ]] || exit 1
output=$(mktemp -d "${TMPDIR:-/tmp}/danmaku.XXXXXXXX")
echo "Captures and log: $output"

launch() {
    "$PYTHON" "$@" >"$output/demo.log" 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true; cat "$output/demo.log" >&2' EXIT
    trap 'exit 130' INT TERM
}

inspect_window() {
    sleep 2
    wid=$(grep -m1 -E '^[0-9]+$' "$output/demo.log")
    xwininfo -id "$wid" -stats
}

capture() {
    kill -0 "$pid"
    echo "Capturing $1"
    ffmpeg -nostdin -loglevel error -f x11grab -video_size "$SCREEN_SIZE" -i "$DISPLAY" \
        -frames:v 1 -vf scale=1280:-2 "$output/$1.png"
    test -s "$output/$1.png"
}

finish() {
    status=0
    wait "$pid" || status=$?
    trap - EXIT INT TERM
    cat "$output/demo.log"
    return "$status"
}
