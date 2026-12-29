# 在 NAS 上部署

[返回首页](../README.md) · [维护与恢复](operations.md) · [排障](../SUPPORT.md)

适用于能运行 Linux amd64 或 arm64 容器的群晖、飞牛、威联通等主机。先确认 Docker 与 Compose 可用，宿主端口空闲，项目名 `yuji-home` 没有被占用。首次初始化前限制访问，只允许你自己的管理设备连接。不要使用访客网络、公开共享卷或路由器端口转发。

以下步骤仅用于 GHCR 新装。GitHub Release 实例请按[对应说明](operations.md#github-releases-v103)维护。

## 用终端分步安装

在 NAS 的私有目录中执行。使用本地 Docker 引擎，清除同名环境变量和 Compose 覆盖。

```sh
git clone https://github.com/YUJI-EV/YUJI.git
cd YUJI
sh scripts/install.sh init
```

这一步只准备和检查配置。用本机编辑器打开 `deploy/.env`，保留生成的密码和主密钥，按接入方式调整下列字段。

| 接入方式 | 配置 | 保护措施 |
| --- | --- | --- |
| 只用本机浏览器 | 保留 `YUJI_HOST=127.0.0.1` 和 `YUJI_PORT=7078` | 仅在宿主访问 |
| NAS 与手机 | `YUJI_HOST` 改成 NAS 自己的可信私网 IPv4，优先选 Tailscale 等加密组网接口 | 限制仅本人设备可达，先确认接口已上线，检查实际端口映射与访问规则 |
| 同机 HTTPS 反代 | 保持回环监听，`YUJI_PUBLIC_BASE_URL` 填手机可达的完整 HTTPS 源地址，`YUJI_SECURE_COOKIE=true` | 代理转发到回环端口，保留 Host，正确报告原始 HTTPS 协议，使用客户端信任的证书 |

明文 HTTP 可能暴露凭据和轨迹。普通局域网建议配合可信 HTTPS，避免共享 Wi-Fi。不要把监听设成所有网卡，不要发布数据库端口。Docker 端口发布可能影响宿主防火墙行为，应从未获准设备核实访问被拒绝后再接车。

```sh
cd deploy
docker compose config -q
docker compose pull
docker compose up -d --wait --wait-timeout 180
docker compose ps
```

等两项服务显示 healthy。在可信设备浏览器中打开你设置的服务地址，端口与 `YUJI_PORT` 一致。手机中的 localhost 指手机本身。使用 HTTPS 反代时，从外部 HTTPS 地址进入后再配对。

## 只用 NAS 容器管理界面

1. 在受保护的目录保存本仓 [Compose 文件](../deploy/docker-compose.yml) 和 [环境示例](../deploy/.env.example)。仅新装时复制示例为 `.env`。在可信离线终端分别运行 `openssl rand -hex 32` 与 `openssl rand -base64 32`，将结果依次填到 `POSTGRES_PASSWORD` 和 `YUJI_MASTER_KEY`。禁止复用。将 `.env` 设为仅管理员可读写。
2. 创建 Compose 项目 `yuji-home`，导入上述文件并显式加载 `.env`。按上表设置监听。检查映射仅有服务的 8080 容器端口，两个命名卷均持久化。不要把密钥写进 YAML。
3. 启动并检查健康状态。若面板忽略摘要、私网绑定、环境文件或健康依赖，请使用终端流程。面板部署请使用 NAS 的停机快照与恢复能力，终端维护脚本针对原仓 Git 检出和默认项目名。
