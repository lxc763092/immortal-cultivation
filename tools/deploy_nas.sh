#!/usr/bin/env bash
# 一键部署到 NAS 并做真实验证
#
# 用法：
#   NAS_HOST=192.168.3.244 NAS_USER=lmc763092 NAS_PASS=*** ./tools/deploy_nas.sh [git-ref]
#
# 行为：
#   1) 用 git archive 打指定 ref（默认 HEAD），保证部署内容与仓库一致
#   2) 上传到 NAS 临时目录并整体重建部署目录
#   3) 在 NAS 上导入资源 + 跑冒烟测试，失败则非 0 退出
set -euo pipefail

REF="${1:-HEAD}"
NAS_HOST="${NAS_HOST:-192.168.3.244}"
NAS_USER="${NAS_USER:-lmc763092}"
NAS_PASS="${NAS_PASS:?请设置 NAS_PASS}"
DEPLOY_DIR="${DEPLOY_DIR:-/vol1/immortal_cultivation_deploy}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> 归档 $REF"
TMP_TAR="$(mktemp /tmp/ic_deploy_XXXX.tar.gz)"
git archive --format=tar.gz -o "$TMP_TAR" "$REF"

SSH=(sshpass -p "$NAS_PASS" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10)
SCP=(sshpass -p "$NAS_PASS" scp -o StrictHostKeyChecking=no)

echo "==> 上传"
"${SCP[@]}" "$TMP_TAR" "$NAS_USER@$NAS_HOST:/tmp/ic_deploy.tar.gz"
rm -f "$TMP_TAR"

echo "==> 重建 $DEPLOY_DIR 并验证"
"${SSH[@]}" "$NAS_USER@$NAS_HOST" bash -s <<EOF
set -e
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"
tar xzf /tmp/ic_deploy.tar.gz -C "$DEPLOY_DIR"
cd "$DEPLOY_DIR"
xvfb-run -a godot3 --path . --editor --quit >/tmp/import.log 2>&1 || true
if grep -E "SCRIPT ERROR|Parse Error|Failed to load resource" /tmp/import.log; then
  echo "!! 导入阶段有错误"; tail -30 /tmp/import.log; exit 1
fi
xvfb-run -a godot3 --path . tests/SmokeTest.tscn --no-window >/tmp/smoke.log 2>&1 || true
if ! grep -q SMOKE_PASS /tmp/smoke.log; then
  echo "!! 冒烟测试失败"; tail -40 /tmp/smoke.log; exit 1
fi
echo "==> 部署成功：$DEPLOY_DIR"
EOF
