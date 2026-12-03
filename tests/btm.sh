#!/bin/bash
# tests/btm.sh -- device acceptance for bottom 0.15.0
# 只读纪律：不进交互 TUI（非 tty 会挂住），只测非交互面。
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "btm: version"           "$B/btm --version" "bottom 0.15.0"
expect_rc0 "btm: help exits rc0"    "$B/btm --help >/dev/null"

summary btm
