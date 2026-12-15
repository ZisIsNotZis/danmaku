#!/bin/bash
. "$(dirname "${BASH_SOURCE[0]}")/verify_common.sh" || exit 1
launch danmaku_engine.py script timeline_test.json --duration 30

sample_cpu() {
    "$PYTHON" - "$pid" "$1" <<'PY'
import os
import sys
import time

def ticks():
    with open(f"/proc/{sys.argv[1]}/stat") as f:
        fields = f.read().rsplit(")", 1)[1].split()
    return int(fields[11]) + int(fields[12])

start = time.monotonic()
before = ticks()
time.sleep(float(sys.argv[2]))
seconds = (ticks() - before) / os.sysconf("SC_CLK_TCK")
elapsed = time.monotonic() - start
print(f"CPU over {elapsed:.1f}s: {100 * seconds / elapsed:.1f}% of one core")
PY
}

sleep 6
capture eng_t6
sample_cpu 10
sleep 4
capture eng_t20
sample_cpu 5
finish
