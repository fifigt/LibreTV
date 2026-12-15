# LibreTV 私人影视站 · 部署指南

本仓库是 [LibreSpark/LibreTV](https://github.com/LibreSpark/LibreTV) 的 fork（AGPL-3.0），并额外附带 **GitHub Codespaces 一键部署配置**。

> LibreTV 本身只是一个"聚合搜索 + 播放"的前端，**不存储、不提供任何影视内容**。
> 内容来自你自己配置的采集站 / 直播源，请仅用于个人学习与自用，注意各采集源站点的版权与合规要求。

## 一、Codespaces 部署（推荐，浏览器打开即用）

GitHub 个人账号的 Codespaces 免费额度为 **每月 60 小时**，用完可等下月或升级。

1. 打开 <https://github.com/fifigt/LibreTV> → 顶部绿色按钮 **Code** → **Create codespace on main**
   （或直接访问 <https://github.com/codespaces/new?repo=fifigt/LibreTV>）
2. 等待环境创建。首次会自动执行 `scripts/bootstrap.sh`：装依赖 → 生产构建 → 生成 `.env` → 启动服务，
   整个过程约 **5-10 分钟**（终端里会实时打印进度）。
3. 构建完成后，在 Codespaces 底部 **PORTS** 面板会看到 **8080**（标签为 LibreTV 影视站）。
   - 点 "Open in Browser" 直接看；或点行尾的 🔗 复制转发地址。
   - 端口是私有的，只有你自己能访问。
4. 输入访问密码。密码由脚本随机生成，同时写在仓库根目录的 `ACCESS.txt` 里，
   也可以在 Codespaces 的 **Terminal** 里执行 `cat ACCESS.txt` 查看。

### 常用命令

```bash
cat ACCESS.txt                     # 查看密码
vim .env                           # 改密码 / 增删影视源
bash scripts/bootstrap.sh restart  # 改完后重启生效
bash scripts/bootstrap.sh           # 修复环境（缺依赖/构建丢失时）
bash scripts/stop.sh               # 停服务
tail -f /tmp/libretv.log           # 看运行日志
```

### 站点内管理

- 登录后进入 **设置 → 源管理**，可随时添加/删除点播采集站、导入 M3U 直播源、批量探活。
- `.env` 里的 `DEFAULT_SOURCES` / `DEFAULT_LIVE_SOURCES` 只是**首次访问时预置**，
  之后以面板里的设置为准；想恢复默认，删掉浏览器本地存储或在面板里重新添加。
- 观看进度与历史存在浏览器 IndexedDB，换设备不同步；换设备想同步可选 LunaTV 这类服务端存储方案。

## 二、Docker Compose 部署（NAS / VPS / 自己的电脑）

仓库自带 `docker-compose.yml`，直接用官方镜像：

```bash
echo "PASSWORD=你的密码" > .env
# 想预置免费源就取消下面两行注释并按 .env.example 填写
docker compose pull && docker compose up -d
```

访问 <http://服务器IP:8080>，输入 `.env` 里的 `PASSWORD`。

镜像地址：`ghcr.io/librespark/libretv:latest`（同时发布在 Docker Hub：`bestzwei/libretv`）。

## 三、注意事项

- **HTTPS**：Codespaces 的转发地址自带 HTTPS，无需额外配置；若自建服务器对外网开放，务必用 Nginx/Caddy/Cloudflare 反代套 TLS，
  否则浏览器会因 Cookie 的 Secure 标记丢弃会话，表现为"密码正确却登不进去"。
- **端口**：本项目固定使用 8080（`npm start` / compose 均为 `8080:8080`）。
- **免费额度**：Codespaces 空闲会自动休眠（省额度），重启后密码和源配置都还在（都在 `.env` 与浏览器本地）。
- **合规**：本项目与内容源均遵循"自用、仅供学习"原则，请勿公开分享你的实例或用于商业用途。
