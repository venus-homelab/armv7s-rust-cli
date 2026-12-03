# 新工具接入流程（Rust 适配版，搬自 ios-armv7-builder 的 C 流水线）

> 定位：往本仓库接入一个纯 Rust CLI 工具的作业流程。骨架复用 C 时代
> 打磨的门禁体系（源锁定→构建→符号门禁→部署→文档→测试），Rust 特有
> 的差异逐条标注。C 侧原文见 `~/ios-armv7-builder/docs/porting-flow.md`。

## 流程总览

| 步 | 做什么 | 产出 | 工具/命令 |
|---|---|---|---|
| 1 | 选版本 | 最新稳定 tag（`git ls-remote --tags`） | 注意 v/无 v 前缀别混排 |
| 2 | 源锁定 | `sources.lock` 一行 + `tools/fetch-src.sh --check` 过 | tag tarball + sha256 |
| 3 | 取源 | `tmp/checkout/<pkg>-<ver>/` | fetch-src + tar 解包 |
| 4 | 平台补丁 | `patches/<pkg>-ios.patch`（如有） | **GNU `patch -p1`**（勿用 git apply，见坑账） |
| 5 | 锁定依赖 | `cp locks/<pkg>-Cargo.lock` 进树 | libc 0.2.189 钉子在此 |
| 6 | 构建+门禁 | `scripts/build.sh` → out/ | 符号门禁自动跑，FAIL = 停 |
| 7 | 部署 | `scripts/deploy.sh` | 三件套 + md5 前置比对 |
| 8 | 设备验收 | `tests/<pkg>.sh` → `run-all.sh` | 只读用例 |
| 9 | 文档 | `docs/TOOLS.md` 加行 | 坑一并记 |

## 与 C 流水线的差异（Rust 侧）

- **源**：git clone 换成 tag tarball + sha256（`sources.lock`），可复现性由
  tarball 锁 + `locks/<pkg>-Cargo.lock`（完整依赖图钉死，含降级补丁）双保险。
- **门禁**：`-undefined dynamic_lookup` 恒真链接姿势不变，符号门禁
  （`tools/check-undefined.sh`）原样复用；Rust 产物额外引入 `__Unwind_*` /
  `__NSGet*` 家族，已设备实测入册（2026-12-03，11 dlsym OK + 2 调用级探针 OK）。
- **UNRESOLVED 处置纪律不变**：设备 dlsym（`tools/device-symprobe.sh`）→
  全 OK 入册 → 门禁重跑；dlsym 盲区（如 NSGet 族）用**调用级探针**拿硬证据。
- **无 deb 打包/池发布**（C 流水线 §6/§9/§10）：本仓库工具手工部署于
  `/var/mobile/.local/bin/`；若未来要进池再搬 make-deb.sh 链。
- **CI**：无（单机流水线，build.sh 即 CI 等价物）。

## 坑账（重建必读）

1. **git apply 在本仓库子目录里会 `Skipped patch` 且 rc=0**（git 2.53，
   非 repo/独立 repo 正常）——tarball 树打补丁**一律 GNU `patch -p1`**，
   失败响亮。应用后必须验证目标行真变了。
2. **libc ≥0.2.190 把 RTM_* 路由常量关进 macos-only 门**：依赖树里有
   sysinfo 的工具（bat/bottom）必须锁 0.2.189（locks/ 已存档）。
3. **build.sh 只收绝对路径或可解析路径**：DIR 已内部绝对化，但传相对
   路径时从仓库根起算（tarball 重建实证过双重解析 bug）。
4. **`--no-default-features` 先行**：C 依赖（jemalloc/onig/git2/pcre2）
   全在 default 或 opt-in features 里，先裁再编，cc-rs 是最后手段。
5. **feature 是加法的**：`--features A` 撤不掉 default 里的 B；要裁 B 就
   改 Cargo.toml（patches/ 存证）或用更小的父 feature。

## 新工具 checklist

```text
[ ] git ls-remote 选最新稳定 tag（MSRV ≤ nightly）
[ ] sources.lock 加行（tarball url + sha256）+ fetch-src --check 过
[ ] tmp/checkout 解包；有 C 依赖风险 → --no-default-features 裁
[ ] 平台补丁（如有）：patches/ 存证 + patch -p1 + 验证目标行
[ ] cp locks/<pkg>-Cargo.lock（首次构建后回存，libc 钉子含内）
[ ] scripts/build.sh → 门禁自动跑（UNRESOLVED → device-symprobe 入册）
[ ] scripts/deploy.sh（md5 前置比对 + 三件套）
[ ] tests/<pkg>.sh 只读用例（断言对齐已验证行为）+ run-all 全绿
[ ] docs/TOOLS.md 加行（tag/参数/体积/冒烟/坑）
```
