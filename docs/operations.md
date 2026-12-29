# 稳定版与维护

[返回首页](../README.md) · [配置网络](nas.md) · [排障](../SUPPORT.md)

## 固定版本与来源

以本仓 [Compose](../deploy/docker-compose.yml) 中的完整多架构摘要为准。应用沿用发布方 GHCR 的 `ghcr.io/edisonluc/yuji-server:v1.0.1`，数据库为 Docker Hub 官方 `postgres:16-alpine`。安装无需 GitHub 账号或私有仓权限。拉取失败先保留当前版本，别把浮动标签或未知镜像当替代品。

本仓安装脚本只接受 `--registry ghcr`。`--image` 必须和当前 Compose 中的服务镜像完全一致，省略时仍使用同一固定值。脚本不会根据地区自动选择 ACR、HTTP 站或其他镜像源。请勿沿用旧脚本的镜像环境变量。

**请勿使用旧 HTTP 镜像包。** 核验时，旧站 amd64 服务包的 SHA-256 与站点提供的校验清单不一致。核对时其中的服务为 `yuji-server:local`，数据库为 PostgreSQL 18。不要将其当作这里的固定版本，不要让 PostgreSQL 16 直接打开 18 的卷，也不要混跑两套升级脚本。已有其他部署先保留原卷、配置和主密钥，按原部署渠道维护，跨主版本须另行验证迁移方案。

本仓独立编写编排和脚本。[公开部署资料](https://github.com/edisonluc/YUJI/tree/b8d21f26ca575c60e4eda5f2d4f8dc06f0d41a2b)是兼容依据及许可、隐私、用户协议与安全政策来源。品牌图及演示画面来自[驭迹组织主页](https://github.com/YUJI-EV/.github/tree/b7b58066bfa9b3eb4ba96db6d536c9e4655d8cc7/assets)，保留原权利归属。

## 备份现有实例

适用于本仓终端安装、未改动的 Git 检出与默认项目名。以下命令从仓库根目录运行。先确认 Docker 指向正确主机、磁盘充足，无其他进程同时操作容器。单独加密保存当前 `deploy/.env`，确认备份能读回。数据快照也含敏感信息，请使用私有加密存储。

```sh
sh scripts/snapshot.sh backup "$HOME/yuji-before-update"
```

[快照脚本](../scripts/snapshot.sh)会停服，记录当前提交 `revision`，检查 PostgreSQL 已停止，把数据库和 `/data` 两个卷打入 `volumes.tar.gz`。每次指定一个不存在的新目录。成功后仍停服，失败时请先检查状态，`partial` 不是可用备份。仅做备份时运行 `sh scripts/install.sh up` 恢复服务。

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

脚本会核对提交、压缩包与空卷，拒绝向已有项目覆盖写入。若恢复中断，保留失败现场，换空白环境排查重试。验证服务健康和历史记录后再切换入口。

## 政策联系邮箱

为避免重复发布个人邮箱，请使用[原隐私政策顶部的公开联系邮箱](https://github.com/edisonluc/YUJI/blob/b8d21f26ca575c60e4eda5f2d4f8dc06f0d41a2b/PRIVACY.md?plain=1#L6)联系开发者。Please use the support email at the top of the linked original policy.
