#!/bin/bash
# tests/fd.sh -- device acceptance for fd 10.5.2 (README/docs/TOOLS.md 已验证行为)
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "fd: version"            "$B/fd --version" "fd 10.5.2"
expect_out "fd: file search finds lexe" "$B/fd -H '^lexe$' /var/mobile/.local/bin --max-results 5 | head -1" "lexe"
expect_out "fd: hidden dir search"  "cd /var/mobile && $B/fd -H -t d -d 3 '^\..?local$' . --max-results 1" "local"

summary fd
