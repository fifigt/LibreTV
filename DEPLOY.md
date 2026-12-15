# LibreTV 私人影视站 · 部署指南（Codespaces 一键版）

本仓库是 [LibreSpark/LibreTV](https://github.com/LibreSpark/LibreTV) 的 fork（AGPL-3.0），额外附带 **GitHub Codespaces 一键部署配置**，浏览器打开即用，手机也能看。

> LibreTV 本身只是「聚合搜索 + 播放」的前端，**不存储、不提供任何影视内容**。
> 内容来自你自己配置的采集站 / 直播源，请仅用于个人学习与自用，注意各采集源站点的版权与合规要求。

## 一、Codespaces 部署（推荐）

GitHub 个人账号的 Codespaces 免费额度为 **每月 60 小时**，用完可等下月或升级。

1. 打开 <https://github.com/fifigt/LibreTV> → 顶部绿色按钮 **Code** → **Create codespace on main**
   （或直接访问 <https://github.com/codespaces/new?repo=fifigt/LibreTV>）
2. 等待环境创建。首次会自动执行 `scripts/bootstrap.sh`：装依赖 → 生产构建 → 生成 `.env` → 启动服务，
   全程约 **5-10 分钟**，Codespaces 终端里会实时打印进度。
3. 构建完成后，底部 **PORTS** 面板会出现 **8080**（标签 LibreTV 影视站），点右侧 🔗 复制转发地址，
   或点 "Open in Browser" 直接打开。
4. 输入访问密码。密码由脚本随机生成，同时写在仓库根目录 `ACCESS.txt`；
   在 Codespaces 终端执行 `cat ACCESS.txt` 也能看到。

### 常用命令

```bash
cat ACCESS.txt                     # 查看密码
vim .env                           # 改密码 / 增删影视源
bash scripts/bootstrap.sh restart  # 改完后重启生效
bash scripts/bootstrap.sh          # 修复环境（缺依赖或构建丢失时）
bash scripts/stop.sh               # 停服务
bash scripts/phone.sh              # 生成手机访问直链 + 二维码
tail -f /tmp/libretv.log           # 看运行日志
```

## 二、手机使用（重点）

### 1. 把端口改成 Public

Codespaces 的端口默认是 Private（只有登录 GitHub 账号的浏览器能开）。手机上要用，必须改一次：

- 在 Codespaces 底部 **PORTS** 面板，点 `8080` 端口右侧的 **...** 按钮
- 把 **Port Visibility** 改成 **Public**

### 2. 拿到手机直链

在 Codespaces 终端执行：

```bash
bash scripts/phone.sh
```

会直接打印形如 `https://<codespace名称>-8080.<你的用户名>.githubpreview.dev` 的地址，
并在仓库根目录生成二维码 `phone-qr.png`，把它发到手机上扫码即可。

### 3. 加到手机桌面（PWA）

- **iPhone**：用 Safari 打开 → 底部「分享」→ **添加到主屏幕**（之后全屏运行，和 App 一样）
- **Android**：用 Chrome 打开 → 右上角菜单 → **安装应用 / 添加到主屏幕**

### 4. 手机端小技巧

- 播放页点击画面进入全屏，横过来看更爽；长按可 3 倍速（项目内置）
- 观看进度与历史存在手机浏览器的 IndexedDB，**换手机不同步**；
  想要多设备同步进度，可换成服务端存储的方案（如 LunaTV）
- Codespaces 空闲会自动休眠省额度。用手机访问前，先在电脑或手机浏览器打开
  <https://github.com/fifigt/LibreTV> → Code 页面点 **Resume** 唤醒（大约 1 分钟内恢复）
- 若 Public 端口在当前网络下打不开（例如公司 WiFi 拦截），可改用手机流量，
  或在 Codespaces 终端跑 `tailscale` / `cloudflared` 等隧道方案自行转发

## 三、站点内管理

- 登录后进入 **设置 → 源管理**，可随时添加/删除点播采集站、导入 M3U 直播源、批量探活。
- `.env` 里的 `DEFAULT_SOURCES` / `DEFAULT_LIVE_SOURCES` 只是**首次访问时预置**，之后以面板设置为准。
- 预置的免费源：`低端影视`（api.apibdzy.com）、`非凡资源`（api.ffzyapi.com）、
  `中文直播 iptv-org`（iptv-org.github.io 的中文频道 M3U，实测 231 个频道）。
- 采集站接口会失效，源管理里批量探活后删掉失效源即可。

## 四、Docker Compose 部署（NAS / VPS / 自己的电脑）

仓库自带 `docker-compose.yml`，直接用官方镜像：

```bash
echo "PASSWORD=你的密码" > .env
# 想预置免费源就按 .env.example 填 DEFAULT_SOURCES / DEFAULT_LIVE_SOURCES
docker compose pull && docker compose up -d
```

访问 `http://服务器IP:8080`，输入 `.env` 里的 `PASSWORD`。

镜像地址：`ghcr.io/librespark/libretv:latest`（同时发布在 Docker Hub：`bestzwei/libretv`）。
手机访问同一局域网时用 `http://内网IP:8080`；外网访问请套 Nginx/Caddy/Cloudflare 的 HTTPS。

## 五、注意事项

- **HTTPS**：Codespaces 转发地址自带 HTTPS，无需额外配置；若自建服务器对外网开放，务必用反代套 TLS，
  否则浏览器会因 Cookie 的 Secure 标记丢弃会话，表现为「密码正确却登不进去」。
- **端口**：本项目固定 8080（`npm start` 与 compose 均为 `8080:8080`）。
- **合规**：本项目与内容源均遵循「自用、仅供学习」原则，请勿公开分享你的实例或用于商业用途。