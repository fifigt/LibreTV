#!/usr/bin/env bash
# 停止 LibreTV 服务
set -euo pipefail
cd "$(dirname "$0")/.."
pkill -f "next-server" >/dev/null 2>&1 || true
pkill -f "next start" >/dev/null 2>&1 || true
pkill -f "npm start" >/dev/null 2>&1 || true
echo "已停止 LibreTV"
