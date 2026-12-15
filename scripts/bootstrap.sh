#!/usr/bin/env bash
# LibreTV Codespaces 一键引导脚本
# 作用：装依赖 -> 生产构建 -> 生成 .env（访问密码与免费影视源）-> 重启服务 -> 自检
# 用法：bash scripts/bootstrap.sh          # 首次初始化 / 修复
#       bash scripts/bootstrap.sh restart  # 只重启服务
set -euo pipefail

cd "$(dirname "$0")/.."
REPO_DIR="$(pwd)"
PORT="${LIBRETV_PORT:-8080}"
HEALTH="http://127.0.0.1:$PORT/api/status"

log() { printf '\033[36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[31m[x] %s\033[0m\n' "$*" >&2; exit 1; }

[ -f package.json ] || die "未找到 package.json，请在仓库根目录运行该脚本"

# ---------- 1. 依赖 ----------
if [ ! -d node_modules ] || [ package.json -nt node_modules ]; then
  log "安装依赖（首次约 2-5 分钟）..."
  npm ci --no-audit --no-fund
else
  log "依赖已就绪，跳过安装"
fi

# ---------- 2. 构建 ----------
if [ ! -f .next/BUILD_ID ]; then
  log "生产构建（首次约 3-8 分钟）..."
  npm run build
else
  log "已存在生产构建，跳过编译"
fi

# ---------- 3. 配置 ----------
if [ ! -f .env ]; then
  log "生成 .env（访问密码 + 免费影视源）..."
  PASSWORD="${LIBRETV_PASSWORD:-}"
  if [ -z "$PASSWORD" ]; then
    PASSWORD="zhuiju$(head -c 12 /dev/urandom | base64 | tr -dc 'a-z0-9' | head -c 9)"
  fi
  cat > .env <<EOF
# 站点访问密码（自行修改后运行 bash scripts/bootstrap.sh restart）
PASSWORD=$PASSWORD
# 预置点播采集站（Apple CMS 接口）
DEFAULT_SOURCES=[{"name":"低端影视","url":"https://api.apibdzy.com/api.php/provide/vod"},{"name":"非凡资源","url":"https://api.ffzyapi.com/api.php/provide/vod"}]
# 预置直播源（M3U）
DEFAULT_LIVE_SOURCES=[{"name":"中文直播 iptv-org","url":"https://iptv-org.github.io/iptv/languages/zho.m3u"}]
# 首页推荐源：douban / bangumi / hot-list
DEFAULT_RECOMMEND_SOURCE=hot-list
EOF
  log "已生成 .env"
else
  log ".env 已存在，保持不变"
fi

# 用 export 逐行注入，避免 JSON 值被 shell 当成花括号展开
while IFS='=' read -r key value; do
  case "$key" in ''|\#*) continue ;; esac
  export "$key=$value"
done < .env
: "${PASSWORD:?PASSWORD 未配置}"

# ---------- 4. 停旧进程 ----------
stop_server() {
  pkill -f "next-server" >/dev/null 2>&1 || true
  pkill -f "next start" >/dev/null 2>&1 || true
  pkill -f "npm start" >/dev/null 2>&1 || true
  for _ in $(seq 1 15); do
    curl -sf -o /dev/null "$HEALTH" 2>/dev/null || break
    sleep 1
  done
  if curl -sf -o /dev/null "$HEALTH" 2>/dev/null; then
    command -v fuser >/dev/null 2>&1 && fuser -k "$PORT/tcp" >/dev/null 2>&1 || true
    sleep 2
  fi
}

if [ "${1:-}" = "restart" ] || pgrep -f "next" >/dev/null 2>&1; then
  log "停止旧进程..."
  stop_server
fi

# ---------- 5. 启动 ----------
log "启动 LibreTV（端口 $PORT）..."
setsid nohup ./node_modules/.bin/next start -p "$PORT" > /tmp/libretv.log 2>&1 < /dev/null &

ok=0
for _ in $(seq 1 60); do
  if curl -sf "$HEALTH" >/dev/null 2>&1; then ok=1; break; fi
  sleep 2
done
if [ "$ok" != "1" ]; then
  echo "---- /tmp/libretv.log ----"
  tail -30 /tmp/libretv.log || true
  die "服务未能在 120 秒内就绪，请查看上方日志"
fi

# ---------- 6. 自检：用 .env 里的密码实际登录一次 ----------
if curl -sS -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' \
     --data "{\"password\":\"$PASSWORD\"}" "http://127.0.0.1:$PORT/api/auth" | grep -q '^200$'; then
  log "自检通过：密码可正常登录"
else
  die "自检失败：.env 中的 PASSWORD 未能登录，请检查 .env 后重跑本脚本"
fi

cat > "$REPO_DIR/ACCESS.txt" <<EOF
LibreTV 私人影视站已启动
访问地址：点击 Codespaces 底部 PORTS 面板里 $PORT 端口的浏览器链接
访问密码：$PASSWORD
（修改 .env 中的 PASSWORD 后，运行：bash scripts/bootstrap.sh restart）
EOF

echo
echo "=================================================="
echo "  LibreTV 已就绪"
echo "  访问密码：$PASSWORD"
echo "  端口：$PORT（Codespaces 的 PORTS 面板点 $PORT 打开）"
echo "  密码同时写入 ACCESS.txt"
echo "=================================================="
