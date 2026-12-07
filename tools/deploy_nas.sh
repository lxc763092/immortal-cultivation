#!/usr/bin/env bash
# 本地验证 + 一键部署到 NAS
#
# 用法：
#   NAS_PASS=*** ./tools/deploy_nas.sh [git-ref]
# 环境变量：
#   GODOT4      Godot 4 可执行文件（默认 /root/tools/godot/godot4）
#   NAS_HOST    NAS 地址（默认 192.168.3.244）
#   NAS_USER    NAS 用户（默认 lmc763092）
#   NAS_PASS    NAS 密码（必填）
#   DEPLOY_DIR  NAS 部署目录（默认 /vol1/immortal_cultivation_deploy）
set -euo pipefail

REF="${1:-HEAD}"
GODOT4="${GODOT4:-/root/tools/godot/godot4}"
NAS_HOST="${NAS_HOST:-192.168.3.244}"
NAS_USER="${NAS_USER:-lmc763092}"
NAS_PASS="${NAS_PASS:?请设置 NAS_PASS}"
DEPLOY_DIR="${DEPLOY_DIR:-/vol1/immortal_cultivation_deploy}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> 1/4 静态检查"
python3 tools/godot4_lint.py .

echo "==> 2/4 本地导入 + 冒烟测试（Godot 4）"
"$GODOT4" --headless --path . --import > /dev/null 2>&1 || true
"$GODOT4" --headless --path . --import > /tmp/deploy_import.log 2>&1 || true
if grep -nE "SCRIPT ERROR|Parse Error|Failed to load script" /tmp/deploy_import.log; then
  echo "!! 导入阶段有脚本错误"; exit 1
fi
timeout 180 "$GODOT4" --headless --path . tests/SmokeTest.tscn > /tmp/deploy_smoke.log 2>&1 || true
if grep -nE "SCRIPT ERROR|Parse Error" /tmp/deploy_smoke.log; then
  echo "!! 冒烟测试出现脚本错误"; tail -40 /tmp/deploy_smoke.log; exit 1
fi
grep -q SMOKE_PASS /tmp/deploy_smoke.log || { echo "!! 冒烟测试失败"; tail -40 /tmp/deploy_smoke.log; exit 1; }

echo "==> 3/4 归档 $REF 并上传"
TMP_TAR="$(mktemp /tmp/ic_deploy_XXXX.tar.gz)"
git archive --format=tar.gz -o "$TMP_TAR" "$REF"
sshpass -p "$NAS_PASS" scp -o StrictHostKeyChecking=no "$TMP_TAR" "$NAS_USER@$NAS_HOST:/tmp/ic_deploy.tar.gz"
rm -f "$TMP_TAR"

echo "==> 4/4 NAS 整体重建 $DEPLOY_DIR"
sshpass -p "$NAS_PASS" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$NAS_USER@$NAS_HOST" bash -s <<REMOTE
set -e
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"
tar xzf /tmp/ic_deploy.tar.gz -C "$DEPLOY_DIR"
echo "部署完成：$DEPLOY_DIR"
ls "$DEPLOY_DIR"
REMOTE
