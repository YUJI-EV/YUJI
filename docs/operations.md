# 稳定版与维护

[返回首页](../README.md) · [配置网络](nas.md) · [排障](../SUPPORT.md)

日常停服请在 `deploy` 目录执行 `docker compose stop`，不要用 `down`。重启和备份需要原容器来核对镜像、挂载和凭据。若已执行 `down`，只剩卷时安装器会拒绝接管。请保留原检出、`deploy/.env`、双卷和已有快照，不要删卷、重建凭据或强行启动。需要恢复时，在另一台同架构空白主机上使用配套快照。

## GitHub Releases v1.0.3

[中文安装](../README.md#免费自托管) · [English setup](../README.en.md#run-your-own-dashboard)

- 在可信的 `v1.0.3` 检出中运行 [安装器](../scripts/install-release.sh)。只从官方 GitHub Release 经 HTTPS 获取 `yuji-server-amd64.tar.gz` 或 `yuji-server-arm64.tar.gz`。固定校验值来自该检出。压缩包仅含应用，数据库需联网拉取。此渠道与私有签名离线包、旧 HTTP 站相互独立。不要用远程脚本管道安装。
- 仅限本机空白环境。保留原实例、备份和同名镜像，勿并发操作 Docker。失败后可能留下镜像、配置或容器，请先检查现场。禁止用 GHCR 安装、升级流程接管。保留 `deploy/.env` 中的 `COMPOSE_FILE`，它选择[本地镜像配置](../deploy/release.yml)。
- 单独加密保存原 `deploy/.env`。在仓库根目录按下方命令停机备份，完整保留快照目录（含提交、渠道、架构和双卷归档）。灾备时在同架构空白主机上检出相同的 `v1.0.3` 提交，先放回原 `deploy/.env`（权限 600），直接执行还原命令。它会重新联网核验镜像，成功后再启动。

Use a trusted checkout of the same tag. The installer fetches the matching application archive over HTTPS from GitHub Releases. Keep this channel separate from signed offline bundles, legacy HTTP downloads and GHCR. Avoid piping downloads into a shell. Use an empty host with exclusive Docker access. Leave existing instances and tags untouched. Inspect any partial state after a failure.

Keep the original `deploy/.env`, including `COMPOSE_FILE`, encrypted separately. From the checkout root, back up to a new private directory. Keep the entire directory with both volumes, revision, channel and architecture. Backup stops both services. The backup command below restarts the service on success. For disaster recovery, use a clean host of the same architecture and the same tagged commit. Put back the original `deploy/.env` (mode 600) and run restore directly. It needs network access to verify and load the images again. Start only after a successful restore.

**停机备份并复启 / Cold backup and restart**

```sh
sh scripts/snapshot.sh backup "$HOME/yuji-release-backup" && sh scripts/install-release.sh start
```

**仅限空白主机还原 / Restore on a separate empty host only**

```sh
sh scripts/snapshot.sh restore "$HOME/yuji-release-backup" && sh scripts/install-release.sh start
```

## GHCR 稳定版

以下安装、升级与回滚步骤仅适用于 GHCR。

以本仓 [Compose](../deploy/docker-compose.yml) 中的完整多架构摘要为准。应用沿用发布方 GHCR 的 `ghcr.io/edisonluc/yuji-server:v1.0.1`，数据库为 Docker Hub 官方 `postgres:16-alpine`。安装无需 GitHub 账号或私有仓权限。拉取失败先保留当前版本，别把浮动标签或未知镜像当替代品。

`scripts/install.sh` 只接受 `--registry ghcr`。`--image` 必须和当前 Compose 中的服务镜像完全一致，省略时仍使用同一固定值。脚本不会根据地区自动选择 ACR、HTTP 站或其他镜像源。请勿沿用旧脚本的镜像环境变量。

**请勿使用旧 HTTP 镜像包。** 核验时，旧站 amd64 服务包的 SHA-256 与站点提供的校验清单不一致。核对时其中的服务为 `yuji-server:local`，数据库为 PostgreSQL 18。不要将其当作这里的固定版本，不要让 PostgreSQL 16 直接打开 18 的卷，也不要混跑两套升级脚本。已有其他部署先保留原卷、配置和主密钥，按原部署渠道维护，跨主版本须另行验证迁移方案。

本仓独立编写编排和脚本。[公开部署资料](https://github.com/edisonluc/YUJI/tree/b8d21f26ca575c60e4eda5f2d4f8dc06f0d41a2b)是兼容依据及许可、隐私、用户协议与安全政策来源。品牌图及演示画面来自[驭迹组织主页](https://github.com/YUJI-EV/.github/tree/b7b58066bfa9b3eb4ba96db6d536c9e4655d8cc7/assets)，保留原权利归属。

## 备份现有实例

适用于本仓终端安装、未改动的 Git 检出与默认项目名。以下命令从仓库根目录运行。先确认 Docker 指向正确主机、磁盘充足，无其他进程同时操作容器。单独加密保存当前 `deploy/.env`，确认备份能读回。数据快照也含敏感信息，请使用私有加密存储。

```sh
sh scripts/snapshot.sh backup "$HOME/yuji-before-update"
```

[快照脚本](../scripts/snapshot.sh)会停服，记录当前提交 `revision`、渠道 `channel` 和架构 `architecture`，检查 PostgreSQL 已停止，把数据库和 `/data` 两个卷打入 `volumes.tar.gz`。每次指定一个不存在的新目录。成功后仍停服，失败时请先检查状态，`partial` 不是可用备份。仅做备份时运行 `sh scripts/install.sh up` 恢复服务。

## 升级

先在仓库根目录检查 `git status --short`，如有本地改动先人工核对。执行 `git fetch origin main` 和 `git diff HEAD..origin/main -- deploy scripts` 确认版本、配置和数据兼容性。按上节备份后再执行以下命令。

```sh
git merge --ff-only origin/main
cd deploy
docker compose config -q
docker compose pull
docker compose up -d --wait --wait-timeout 180
docker compose ps
```

从可信浏览器核对页面和记录。只拉镜像不会改变锁定的摘要。不要删除卷或重建主密钥。如果尚未启动新版，可在保留原配置的情况下用备份记录的旧版编排重启。

## 回滚到备份时点

新版启动过就可能已迁移数据库。先停止异常实例并保留现场，避免两个实例同时接车。使用同架构的独立空白 Docker 环境，仅恢复自己保管、来源可信且完整的快照。恢复会回到备份时点，之后的数据不会自动合并。

```sh
git clone https://github.com/YUJI-EV/YUJI.git YUJI-recovery
cd YUJI-recovery
git switch --detach "$(cat "$HOME/yuji-before-update/revision")"
```

将配套的原 `.env` 安全放回 `deploy/.env`，权限设为 600。若换机，先复核监听地址。**恢复之前不要运行安装脚本**。将快照目录放回上述路径后执行以下命令。

```sh
sh scripts/snapshot.sh restore "$HOME/yuji-before-update"
sh scripts/install.sh up
```

脚本会核对提交、渠道、架构、压缩包与空卷，拒绝向已有项目覆盖写入。若恢复中断，保留失败现场，换空白环境排查重试。验证服务健康和历史记录后再切换入口。

## 政策联系邮箱

为避免重复发布个人邮箱，请使用[原隐私政策顶部的公开联系邮箱](https://github.com/edisonluc/YUJI/blob/b8d21f26ca575c60e4eda5f2d4f8dc06f0d41a2b/PRIVACY.md?plain=1#L6)联系开发者。Please use the support email at the top of the linked original policy.
