#!/bin/bash
# tests/zoxide.sh -- device acceptance for zoxide 0.10.0
# 只读纪律：不跑 `zoxide add`（会写 ~/Library 可自述的 db 文件）。
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "zoxide: version"        "$B/zoxide --version" "zoxide 0.10.0"
expect_rc0 "zoxide: help exits rc0" "$B/zoxide --help >/dev/null"

summary zoxide
