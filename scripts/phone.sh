#!/usr/bin/env bash
# 生成手机访问直链与二维码（GitHub Codespaces 环境）
set -euo pipefail

PORT="${LIBRETV_PORT:-8080}"
DOMAIN="${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}"
NAME="${CODESPACE_NAME:-}"

if [ -z "$DOMAIN" ] || [ -z "$NAME" ]; then
  echo "当前不在 GitHub Codespaces 环境中。"
  echo "请手动拼接访问地址：https://<codespace名称>-$PORT.<你的用户名>.githubpreview.dev"
  exit 1
fi

URL="https://${NAME}-${PORT}.${DOMAIN}"

echo "=============================================="
echo "  手机访问地址"
echo "  $URL"
echo "=============================================="
echo
echo "使用前请做一步设置："
echo "  1) 在 Codespaces 底部 PORTS 面板，点 $PORT 端口右侧的 ... 按钮"
echo "  2) 把 Port Visibility 从 Private 改成 Public"
echo "  3) 手机浏览器直接打开上面的链接（无需登录 GitHub）"
echo
echo "加到手机桌面："
echo "  iPhone Safari：分享按钮 -> 添加到主屏幕"
echo "  Android Chrome：右上角菜单 -> 安装应用 / 添加到主屏幕"
echo

if command -v curl >/dev/null 2>&1; then
  if command -v python3 >/dev/null 2>&1; then
    ENC=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$URL")
  else
    ENC="$URL"
  fi
  if curl -sSf --max-time 25 "https://api.qrserver.com/v1/create-qr-code/?size=320x320&margin=8&data=$ENC" -o phone-qr.png 2>/dev/null; then
    echo "二维码已保存：$(pwd)/phone-qr.png（发到手机上扫一扫）"
  else
    echo "（二维码生成失败，把上面的链接手动复制到手机即可）"
  fi
else
  echo "（当前环境没有 curl，复制上面的链接到手机即可）"
fi