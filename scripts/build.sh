#!/bin/bash
# usage: scripts/build.sh <tool-dir> <bin-name> [extra cargo args...]
# 构建 armv7s-apple-ios release，产物拷到 out/，并校验非空
# （准则 15：编译失败但部署照跑必防——build 与 deploy 必须分离确认）。
set -eu
DIR="$1"; BIN="$2"; shift 2
P="$HOME/homelab/armv7s-rust-cli"
source "$P/scripts/env.sh"
cd "$DIR"
cargo build --release --target armv7s-apple-ios -Zbuild-std=panic_abort,core,std "$@"
BIN_PATH="$DIR/target/armv7s-apple-ios/release/$BIN"
test -s "$BIN_PATH" || { echo "BUILD FAILED: $BIN_PATH missing/empty"; exit 1; }
mkdir -p "$P/out"
cp "$BIN_PATH" "$P/out/$BIN"
ls -la "$P/out/$BIN"
echo "BUILD OK -> out/$BIN"
