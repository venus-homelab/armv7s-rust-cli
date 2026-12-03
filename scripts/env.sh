#!/bin/bash
# armv7s-apple-ios Rust 交叉编译环境（source 本文件）。
# 铁律：所有 export 独立成行 —— `export A=1 B=$A` 同链展开时 A 还是空
# （2026-11-29 lexe ios-cc.sh 实证，IOS_SYSROOT not set）。
export PATH="$HOME/.cargo/bin:$PATH"
export RUSTUP_TOOLCHAIN=nightly
export SDKROOT="$HOME/ios-tool/iPhoneOS10.3.sdk"
export IOS_SYSROOT="$SDKROOT"
export IPHONEOS_DEPLOYMENT_TARGET=10.3
export IOS_LD64="$HOME/ios-tool/x-ld64/bin/x86_64-apple-darwin13.4.0-ld"
export IOS_STUBDIR="$HOME/ios-tool"
export RUSTFLAGS="-C target-feature=-neon -C debuginfo=0"
export CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_TARGET_ARMV7S_APPLE_IOS_LINKER="$HOME/homelab/armv7s-rust-cli/scripts/ios-link.sh"
export CC_armv7s_apple_ios="$HOME/homelab/armv7s-rust-cli/scripts/ios-cc.sh"
export AR_armv7s_apple_ios="$HOME/ios-armv7-builder/tools/darwin-ar"
export RANLIB_armv7s_apple_ios="$HOME/ios-armv7-builder/tools/darwin-ranlib"
