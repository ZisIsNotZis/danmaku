#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/verify_common.sh" || exit 1
launch danmaku_storm.py
inspect_window
sleep 4
capture storm_t6
sleep 10
capture storm_t16
sleep 10
capture storm_t26
finish
