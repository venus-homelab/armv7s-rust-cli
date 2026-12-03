# armv7s-rust-cli — Rust CLI 工具箱 for iPad4

把纯 Rust 的现代 CLI 工具交叉编译到 iPad4（A6X / armv7s / iOS 10.3.3），
给设备上的 agent（pi/lexe）与人共同使用。

**已验证的生态**：Rust→armv7s 通路继承自
[uutils-ipad](https://github.com/venus-homelab/uutils-ipad)（106 工具全通）与
[lexe-armv7s-patches](https://github.com/venus-homelab/lexe-armv7s-patches)
（QuickJS 运行时），链接驱动 `scripts/ios-link.sh` 与 cc-rs 驱动
`scripts/ios-cc.sh` 均直接复用，未改动。

## 使用

```sh
# 1. 取源码（tools/ 已 gitignore）
git clone --depth 1 --branch <tag> <repo> tools/<name>

# 2. 构建（产物落 out/，自动 test -s 校验）
scripts/build.sh tools/<name> <bin-name> [cargo args...]

# 3. 部署（流式 + 设备侧校验 + 三件套 + md5 双端比对）
scripts/deploy.sh <bin-name> <device-name>

# 4. 设备冒烟
ssh ipad '~/.local/bin/<name> --version'
```

## 工具清单

| 工具 | 版本 | 体积 | 状态 |
|---|---|---|---|
| fd | 10.5.2 | 3.3M | ✅ 裁 jemalloc（C） |
| zoxide | 0.10.0 | 1.1M | ✅ 直编 |
| hyperfine | 2.0.0 | 1.4M | ✅ 直编（内存走 getrusage） |
| ripgrep | 16.0.0 | 6.0M | ✅ 直编（pcre2 是 opt-in，默认不带） |
| bat | 0.27.0 | 7.1M | ✅ onig→fancy-regex 补丁；git=gix 纯 Rust |
| bottom | 0.15.0 | 4.2M | ✅ 裁 battery/nvidia/zfs |

合计 23.1M，全部部署于设备 `/var/mobile/.local/bin/`。

**A6X 基线（hyperfine 实测）**：rg 比 BSD grep 快 8.4x / 省 27.8x 内存；
小目录上 BSD find 反超 fd（fd 价值在体验而非小树速度）。

各工具的 feature 裁剪与踩坑细节见 [docs/TOOLS.md](docs/TOOLS.md)。

## 重建环境

rustup nightly + rust-src（armv7s-apple-ios 是 tier 3，`-Zbuild-std`），
clang + x-ld64 + tbd 桩（`~/ios-tool`，同 uutils/lexe 生态）。全部环境变量
集中在 `scripts/env.sh`（逐行 export，禁止同链 `export A=1 B=$A`）。
