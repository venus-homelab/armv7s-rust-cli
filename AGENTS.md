# armv7s-rust-cli 项目准则

## 构建/部署固定套路（勿改）

1. 环境变量只从 `scripts/env.sh` 来，**逐行 export**（同链 `export A=1 B=$A`
   拿空值，lexe 时代实证）。
2. build 与 deploy **永远分离**：`scripts/build.sh` 产物落 `out/` 并 test -s；
   `scripts/deploy.sh` 再做流式部署 + 设备侧 test -s + 三件套 + md5 比对。
   禁止 build && deploy 串链（准则 15）。
3. 部署目标固定 `/var/mobile/.local/bin/`，新 inode mv 就位 + `ldid -S`。
4. 设备 SSH 别名 `ipad`，无 sftp，`cat | ssh 'cat >'` 流式。

## 工具移植规则

1. **C 依赖一律裁**：pcre2（ripgrep）、git2/libgit2（bat）、onig（bat/syntect）
   都是 C。能用 `--no-default-features` + 精选 features 就不要赌 cc-rs。
   cc-rs 通路本身是好的（ios-cc.sh，lexe/ring 实证），仅在裁不动时启用。
2. **版本选最新稳定 tag**，clone 前先 `git ls-remote --tags` 确认；MSRV 超
   nightly 就降一档 tag。
3. **每个工具记录**进 docs/TOOLS.md：tag、裁剪参数、体积、冒烟结果、坑。
4. **iOS 运行时边界**（uutils 经验）：无 LD_PRELOAD、不能 settime、utmpx 空；
   工具若依赖 /proc（Linux-only 特性，如 hyperfine 内存统计）应自动降级，
   若编译期硬依赖则裁 feature。
5. 平台补丁放 `patches/<tool>-*.patch`，clone 后 git apply，重建步骤写 README。

## 坑账（本仓库）

- （待记）
