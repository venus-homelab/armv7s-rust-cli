#!/bin/bash
# tests/rg.sh -- device acceptance for ripgrep 16.0.0
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "rg: version"            "$B/rg --version" "ripgrep 16.0.0"
expect_out "rg: stdin search"       "echo hello-rg-world | $B/rg hello-rg" "hello-rg-world"
expect_out "rg: recursive dir search" \
    "$B/rg -l armv7s /var/mobile/.local/bin 2>/dev/null | head -1" "bak"
expect_out "rg: count in known file" "$B/rg -c dropbear $B/osshd-daemon.sh" "5"

summary rg
