#!/bin/bash
# tests/bat.sh -- device acceptance for bat 0.27.0（regex-fancy 引擎 + 内嵌资源）
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "bat: version"           "$B/bat --version" "bat 0.27.0"
expect_out "bat: rust highlighting colored" \
    "printf 'fn main(){}\n' | $B/bat --color=always --style=plain -l rs --paging=never" "fn"
expect_out "bat: languages embedded" "$B/bat --list-languages | head -1" ":"
expect_rc0 "bat: themes listed"     "$B/bat --list-themes >/dev/null"

summary bat
