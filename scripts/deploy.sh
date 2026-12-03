#!/bin/bash
# usage: scripts/deploy.sh <out-bin-name> <device-name>
# 部署链：源产物 test -s -> cat 流式 -> 设备侧 test -s -> ldid 前 md5 比对
# -> 三件套 (chmod/chown/ldid -S) -> mv 原子就位 -> ldid -e 验签。
# 注意：ldid -S 会改写 Mach-O 字节（追加签名块），所以 md5 必须取在签名之前；
# 签名后以 ldid -e 非空作为"已签"证据。
# 设备无 md5 命令：优先 md5sum，回退 uutils coreutils 多调用。
set -eu
LOCAL="$1"; NAME="$2"
P="$HOME/homelab/armv7s-rust-cli"
test -s "$P/out/$LOCAL" || { echo "DEPLOY ABORT: out/$LOCAL missing/empty"; exit 1; }
MD5_LOCAL=$(md5sum "$P/out/$LOCAL" | cut -d' ' -f1)
D="/var/mobile/.local/bin/$NAME"
OUT=$(ssh ipad "cat > $D.new && test -s $D.new && \
  (md5sum $D.new 2>/dev/null || /var/mobile/.local/bin/coreutils md5sum $D.new) | cut -d' ' -f1 && \
  chmod 755 $D.new && chown mobile:mobile $D.new && ldid -S $D.new && mv $D.new $D" < "$P/out/$LOCAL")
MD5_DEV=$(echo "$OUT" | head -1)
if [ "$MD5_LOCAL" != "$MD5_DEV" ]; then
  echo "DEPLOY MD5 MISMATCH: $NAME (local=$MD5_LOCAL dev=$MD5_DEV)"; exit 1
fi
# 注意：ldid -S 不带 entitlements 时，ldid -e 输出为空是正常现象（≠未签）。
# 无签二进制 exec 即被内核 SIGKILL(137)，所以"能跑"由各工具冒烟步骤验证；
# 这里只确认文件就位且可执行。
ssh ipad "test -x $D" || { echo "DEPLOY NOT EXECUTABLE: $NAME"; exit 1; }
echo "DEPLOY OK: $NAME md5=$MD5_LOCAL（能否 exec 由冒烟验证）"
