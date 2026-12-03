# 各工具移植记录

| 工具 | 版本 tag | 构建参数 | 体积 | 冒烟 | 备注 |
|---|---|---|---|---|---|
| fd | v10.5.2 | `--no-default-features --features completions` | 3.3M | ✅ 正则+隐藏搜索 | 裁 use-jemalloc（C；上游因 Catalina bug 已禁 macOS，iOS 同族 Mach-O 一并裁） |
| zoxide | v0.10.0 | 默认（default=[]） | 1.1M | ✅ add/query | — |
| hyperfine | v2.0.0 | 默认 | 1.4M | ✅ 真跑基准+内存统计 | 内存走 getrusage，Darwin 可用 |
| ripgrep | 16.0.0 | 默认 | 6.0M | ✅ 计数/目录多线程/管道 | pcre2 为 opt-in feature，默认纯 Rust；jemalloc 仅 musl64 |
| bat | v0.27.0 | `--no-default-features --features application,git` | 7.1M | ✅ 语法高亮/语言主题内嵌 | patches/bat-ios.patch：minimal-application 里 regex-onig→regex-fancy；git=gix 纯 Rust 不用裁；libc 降 0.2.189 |
| bottom | 0.15.0 | `--no-default-features` | 4.2M | ✅ TUI 启动正常 | 裁 battery/nvidia/zfs（iPad 无意义）；tag 无 v 前缀；libc 降 0.2.189 |

## 设备基线（hyperfine，A6X 实测 2026-12-03）

| 对照 | 耗时 | 内存 |
|---|---|---|
| rg vs BSD grep（搜 /var/mobile/.local） | 559ms vs 4670ms（**8.4x**） | 2.3M vs 64.6M（**27.8x**） |
| fd vs BSD find（列 /var/mobile/.local 全文件） | 98ms vs 45ms（find 快 2.2x） | 2.6M vs 0.6M（find 省 4.6x） |

注：小目录上 BSD find 反超 fd（find 无正则/gitignore 开销，纯 readdir）。
fd 的价值在体验（正则+类型过滤+彩色），大数据量树才谈得上速度。

## 构建环境坑账

- **libc ≥0.2.190 把 RTM_* 路由常量关进 macos-only 门**（`cfg_if!`
  `#[cfg(target_os = "macos")]`），iOS 拿不到 → sysinfo 0.33 的
  `unix/apple/network.rs` 编译炸 `unresolved import libc::RTM_IFINFO2`。
  解法：`cargo update -p libc --precise 0.2.189`（≤0.2.189 全 apple 顶层
  定义）。bat（bugreport→sysinfo）与 bottom（sysinfo 是核心）都中招。

- **ldid -S 改字节**：签名会追加 Mach-O 签名块，部署后 md5 必比不上源文件。
  deploy.sh 的 md5 取在设备侧 ldid **之前**；签名后仅 test -x，能否 exec
  （内核肯不肯放行）由冒烟验证。无签 = SIGKILL(137) 无崩溃报告。
- **ldid -e 空输出 ≠ 未签**：`-S` 不带 entitlements 时 `-e` 提取不到东西。
  lexe 当年有输出是因为带了 entitlements 文件。
- **设备无 md5 命令**：用 uutils coreutils 多调用回退
  （`/var/mobile/.local/bin/coreutils md5sum`）。
- **ssh 非交互 PATH 不含 ~/.local/bin**：冒烟一律全路径
  `/var/mobile/.local/bin/<tool>`。
- **linker 警告属正常**：`-undefined dynamic_lookup deprecated` +
  `tbd built for iOS Simulator`——uutils/lexe 同款姿势，106 工具实证无害。
- **write 工具产出的 .sh 无执行位**：写完 `chmod 755 scripts/*.sh`。
- **bottom tag 无 v 前缀**：`git ls-remote` 排序时别把 v/无 v 混排。
