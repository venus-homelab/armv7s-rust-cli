#!/bin/bash
# tests/hyperfine.sh -- device acceptance for hyperfine 2.0.0
source "$(dirname "$0")/lib.sh"
B=/var/mobile/.local/bin

expect_ver "hyperfine: version"     "$B/hyperfine --version" "hyperfine 2.0.0"
expect_out "hyperfine: real benchmark runs" \
    "$B/hyperfine -N --style basic --warmup 1 --min-runs 2 'true' 2>/dev/null" "Time"

summary hyperfine
