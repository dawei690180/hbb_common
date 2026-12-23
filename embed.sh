#!/usr/bin/env bash
# azzamax 定制客户端: 内置自托管服务器 + 改名补丁
# 用法: 在 rustdesk 源码仓库根目录执行  ./embed.sh
# 幂等: 重复执行不会重复替换
set -euo pipefail

CFG="libs/hbb_common/src/config.rs"
[ -f "$CFG" ] || { echo "找不到 $CFG (请在 rustdesk 仓库根运行, 且已初始化子模块)"; exit 1; }

# 目标值(来自 build.env)
RDS="120.24.227.171"
PUBKEY="LoehoY6M6iMhaZMOWZ8dVsFgwrSPcFai9CvdJmAKDaM="
APPNAME="azzamax"

apply(){ # apply <描述> <旧串> <新串>
  local desc="$1" old="$2" new="$3"
  if grep -qF "$new" "$CFG"; then echo "[skip] $desc 已应用"; return; fi
  grep -qF "$old" "$CFG" || { echo "[WARN] $desc 未找到原文, 可能上游已变"; return; }
  perl -pi -e "s#\Q$old\E#$new#g" "$CFG"
  echo "[ok] $desc"
}

# 1) 默认信号服务器 -> 你的 hbbs
apply "内置 RENDEZVOUS_SERVERS=$RDS" '&["rs-ny.rustdesk.com"]' "&[\"$RDS\"]"
# 2) 内置服务器公钥 -> 你的 id_ed25519.pub
apply "内置 RS_PUB_KEY" '"OeVuKk5nlHiXp+APNn0Y3pC1Iwpwn44JGqrQCsWqmBw="' "\"$PUBKEY\""
# 3) 应用名 RustDesk -> azzamax (决定配置目录/IPC/部分标识)
apply "APP_NAME=$APPNAME" 'RwLock::new("RustDesk".to_owned())' "RwLock::new(\"$APPNAME\".to_owned())"

echo
echo "补丁完成。下一步: 若需锁死'不可被用户修改 ID/服务器', 见 SETUP.md 的[锁定]段落。"
echo "验证: grep -nE '120.24.227.171|$APPNAME' $CFG | head"
