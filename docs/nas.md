# 在 NAS 上部署

[返回首页](../README.md) · [维护与恢复](operations.md) · [排障](../SUPPORT.md)

适用于能运行 Linux amd64 或 arm64 容器的群晖、飞牛、威联通等主机。请先确认 Docker 与 Compose 可用。新装时确保宿主端口空闲且项目名 `yuji-home` 未被占用。首次初始化前限制访问，只允许你自己的管理设备连接。不要使用访客网络、公开共享卷或路由器端口转发。

## 选择可信网络

| 接入方式 | 配置 | 保护措施 |
| --- | --- | --- |
| 只用本机浏览器 | 保留 `YUJI_HOST=127.0.0.1` 和 `YUJI_PORT=7078` | 仅在宿主访问 |
| NAS 与手机 | `YUJI_HOST` 改成 NAS 自己的可信私网 IPv4，优先选 Tailscale 等加密组网接口 | 限制仅本人设备可达，先确认接口已上线，检查实际端口映射与访问规则 |
| 同机 HTTPS 反代 | 保持回环监听，`YUJI_PUBLIC_BASE_URL` 填手机可达的完整 HTTPS 源地址，`YUJI_SECURE_COOKIE=true` | 代理转发到回环端口，保留 Host，正确报告原始 HTTPS 协议，使用客户端信任的证书 |

明文 HTTP 可能暴露凭据和轨迹。普通局域网建议配合可信 HTTPS，避免共享 Wi-Fi。不要把监听设成所有网卡，不要发布数据库端口。Docker 端口发布可能影响宿主防火墙行为，应从未获准设备核实访问被拒绝后再接车。

## GitHub Release 接入手机

仅适用于已用本仓 `v1.0.3` 安装的原实例。先单独加密保存原 `deploy/.env`，按上表编辑网络字段，保持权限 600。不要修改 `YUJI_MASTER_KEY`、`POSTGRES_PASSWORD` 和 `COMPOSE_FILE`，不要重复添加配置键。

使用 **Android 直装版** 时，请在可信设备上核对正式版 `YUJI-1.0.3.apk`，文件应为 84176542 字节，文件 SHA-256 应为 `51ba360fc08c6ccb831b4d1e480a45ca4bd16393cef1b99412f716f897e30cae`。两项完全一致后，用 Android SDK Build Tools 的 `apksigner verify --print-certs YUJI-1.0.3.apk` 验签。仅在验签成功且只有一位签名者时，将其证书摘要（`Signer #1 certificate SHA-256 digest`）填入 `YUJI_ANDROID_CERT_SHA256`。切勿填入文件摘要。任何一步缺失或不符都应停止，保留空值和严格验证。

**使配置生效需要重建应用容器**，平时的 `start` 只复启原容器。改完后，在原检出根目录完整执行下方命令，使用全新的备份目录，期间不要再改配置或操作 Docker。第一步核验原实例与凭据并停机备份，成功后 Compose 才用本地镜像按新配置重建应用，保留双卷。

```sh
sh scripts/snapshot.sh backup "$HOME/yuji-before-network" &&
  (cd deploy && docker compose -f docker-compose.yml -f release.yml up -d --pull never --wait --wait-timeout 180 yuji)
```

失败时保留现场，勿跳过备份单独执行后半段。成功后核对访问范围，再用手机打开可信地址配对。参阅[备份与还原](operations.md#github-releases-v103)。

## GHCR 终端新装

在 NAS 的私有目录中执行。使用本地 Docker 引擎，清除同名环境变量和 Compose 覆盖。

```sh
git clone https://github.com/YUJI-EV/YUJI.git
cd YUJI
sh scripts/install.sh init
```

这一步只准备和检查配置。用本机编辑器打开 `deploy/.env`，保留生成的密码和主密钥，按接入方式调整上表字段。

```sh
cd deploy
docker compose config -q
docker compose pull
docker compose up -d --wait --wait-timeout 180
docker compose ps
```

等两项服务显示 healthy。在可信设备浏览器中打开你设置的服务地址，端口与 `YUJI_PORT` 一致。手机中的 localhost 指手机本身。使用 HTTPS 反代时，从外部 HTTPS 地址进入后再配对。

## GHCR 新装使用 NAS 容器管理界面

1. 在受保护的目录保存本仓 [Compose 文件](../deploy/docker-compose.yml) 和 [环境示例](../deploy/.env.example)。仅新装时复制示例为 `.env`。在可信离线终端分别运行 `openssl rand -hex 32` 与 `openssl rand -base64 32`，将结果依次填到 `POSTGRES_PASSWORD` 和 `YUJI_MASTER_KEY`。禁止复用。将 `.env` 设为仅管理员可读写。
2. 创建 Compose 项目 `yuji-home`，导入上述文件并显式加载 `.env`。按上表设置监听。检查映射仅有服务的 8080 容器端口，两个命名卷均持久化。不要把密钥写进 YAML。
3. 启动并检查健康状态。若面板忽略摘要、私网绑定、环境文件或健康依赖，请使用终端流程。面板部署请使用 NAS 的停机快照与恢复能力，终端维护脚本针对原仓 Git 检出和默认项目名。
