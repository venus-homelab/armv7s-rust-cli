#!/bin/bash
# usage: scripts/build.sh <tool-dir> <bin-name> [extra cargo args...]
# 构建 armv7s-apple-ios release，产物拷到 out/，并校验非空
# （准则 15：编译失败但部署照跑必防——build 与 deploy 必须分离确认）。
set -eu
DIR="$(cd "$1" && pwd)"   # 绝对化：cd 之后相对路径会双重解析（tarball 重建实证）
BIN="$2"; shift 2
P="$HOME/homelab/armv7s-rust-cli"
source "$P/scripts/env.sh"
cd "$DIR"
cargo build --release --target armv7s-apple-ios -Zbuild-std=panic_abort,core,std "$@"
BIN_PATH="$DIR/target/armv7s-apple-ios/release/$BIN"
test -s "$BIN_PATH" || { echo "BUILD FAILED: $BIN_PATH missing/empty"; exit 1; }
# 符号门禁（porting-flow §5）：链接恒真姿势下唯一真闸。
# ios-link.sh 与 C 时代 cc-wrapper 同用 -undefined dynamic_lookup，漏符号
# 只在设备上炸；未定义符号必须全部可从设备 dylib 白名单解析。
"$P/tools/check-undefined.sh" "$BIN_PATH"
mkdir -p "$P/out"
cp "$BIN_PATH" "$P/out/$BIN"
ls -la "$P/out/$BIN"
echo "BUILD OK -> out/$BIN"
