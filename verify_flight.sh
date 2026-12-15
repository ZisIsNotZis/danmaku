#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/verify_common.sh" || exit 1
launch danmaku.py
inspect_window
capture shot_t2
sleep 3
capture shot_t5
finish
