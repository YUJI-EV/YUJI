<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/yuji-dark.png">
  <img src="assets/yuji-light.png" alt="驭迹 YUJI" width="228">
</picture>

<h1>这一程，电都用在哪儿了？</h1>

小米汽车车主的第三方只读数据伴侣。回看行程、补能和每月电耗，数据可留在自己的 NAS 上。

**[免费自托管](#免费自托管)**　·　[下载客户端](#下载客户端)　·　[官网](http://120.77.24.160:18000/)　·　[NAS 指南](docs/nas.md)　·　[English](README.en.md)

**[小米汽车车主 · 报名首批体验](https://github.com/YUJI-EV/YUJI/blob/main/docs/trial.md)**　已自托管的车主也欢迎。云体验暂只登记意向，可先试用本地演示。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/journey-dark.webp">
  <img src="assets/journey-light.webp" alt="驭迹车况演示，出发前查看剩余电量、续航和胎压" width="100%">
</picture>

</div>

## 下载客户端

想先体验？打开支持本地演示的客户端，用样例浏览，无需登录或接车。

| 平台 | 入口 | 使用方式 |
| --- | --- | --- |
| iOS 18+ | [App Store](https://apps.apple.com/us/app/id6844542925) · [TestFlight](https://testflight.apple.com/join/ywDWHKna) | 以所在地区和测试名额为准 |
| Android 10+ | [官网下载页](http://120.77.24.160:18000/download#android) | 安装前核对可信发布来源，配对见 [FAQ](SUPPORT.md) |
| 车主网页版 | [部署到自己的主机](#免费自托管) | 已随服务提供，无需另装前端 |

**个人非商用自托管完全免费**，自备主机、存储和网络，无需云激活码。没有常开主机也可以了解[云托管](http://120.77.24.160:18000/docs#cloud)，**限时免费**，凭激活码开通，以空间有效期及已有约定为准。官网目前提供 HTTP 导航，请勿在明文网页输入凭据或直接执行下载的脚本。

## 免费自托管

适合全新安装。准备 Linux amd64 或 arm64 主机、Git、OpenSSL、Docker Engine 和支持 `up --wait` 的 Docker Compose v2.20+。使用本机 Docker，确认没有名为 `yuji-home` 的旧项目。已有实例请先看[版本与迁移](docs/operations.md)。

### GitHub Releases 新装 · v1.0.3

另需 curl 和 sha256sum。仅在 [v1.0.3](https://github.com/YUJI-EV/YUJI/releases/tag/v1.0.3) 发布后使用。确认官方仓库和标签可信，选用全新私有目录。无需登录或令牌。

```sh
git clone --branch v1.0.3 --single-branch https://github.com/YUJI-EV/YUJI.git YUJI-1.0.3 && cd YUJI-1.0.3 && sh scripts/install-release.sh
```

[安装器](scripts/install-release.sh)按本机架构下载应用，核对 SHA-256、架构和镜像 ID。**分发标签为 `yuji-server:1.0.3`，服务内显示 1.0.0**。另从 Docker Hub 拉取固定摘要的 PostgreSQL 16。仅限新装，和下方 GHCR 方式二选一。请立即单独加密保存 `deploy/.env`，参阅 [Release 备份与恢复](docs/operations.md#github-releases-v103)。

### GHCR 稳定版 · v1.0.1

```sh
git clone https://github.com/YUJI-EV/YUJI.git
cd YUJI
sh scripts/install.sh --registry ghcr \
  --image ghcr.io/edisonluc/yuji-server:v1.0.1@sha256:217177cbab7f38f786e2c89dbbac8a53ea12d656c154e9265d993c84fa866c4f
```

[安装脚本](scripts/install.sh)在本机生成两项随机凭据，保存在 `deploy/.env`。它会按 [Compose 文件](deploy/docker-compose.yml)启动 **YUJI v1.0.1 + PostgreSQL 16**，等待健康检查通过。两个镜像均按摘要固定，支持匿名拉取。请单独加密备份 `.env`，旧数据无法靠重新生成主密钥解密。

### 首次访问

1. 在宿主机打开 [本机车主网页](http://127.0.0.1:7078/)。默认仅本机可见，远程主机、NAS 和手机请先配置[可信网络](docs/nas.md)。
2. 先设置独立的强密码。仅在自己控制的可信服务内按页面提示授权，选择本人拥有或获准访问的车辆。
3. 在网页设置中为受支持的客户端生成一次性配对码，用手机连接同一服务。配对码、链接和截图都应保密。

[手动 Compose 与 NAS](docs/nas.md) · [备份、升级与回滚](docs/operations.md) · [常见问题](SUPPORT.md) · [反馈故障](https://github.com/YUJI-EV/YUJI/issues/new?template=problem.yml)

## 从一段通勤到整月用车

- **回看行程**　按天找出同一条通勤路线，对照里程、用时和电耗。
- **读懂充电**　把充电功率和电量放在一起看，找到功率开始回落的时刻。
- **比较日常与远行**　在车主网页上对照每日里程和百公里电耗，看看哪几天跑得远、哪几天更省电。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/web-stats-dark.webp">
  <img src="assets/web-stats-light.webp" alt="车主网页演示，蓝色柱形为每日里程，橙色折线为百公里电耗" width="100%">
</picture>

以上为演示画面。实际功能取决于客户端、服务版本、配置和授权。

## 隐私与使用边界

自托管数据由你管理，选择云托管后由托管空间处理。地图、可选 AI 简评和 Android 直装版更新与运行遥测等联网行为详见[隐私政策](PRIVACY.md)。安全问题请走[私密通道](SECURITY.md)。

驭迹是独立第三方工具，与小米汽车及其他车企无隶属、合作、授权或背书关系。仅只读展示，不提供控车。行驶中请勿操作，车况与安全提示以实车仪表为准。

本仓公开个人部署配置、脚本和文档，允许为个人部署复制与修改。**服务端镜像为个人非商用免费专有软件，未开放源码**。请遵守[镜像许可](PROPRIETARY-IMAGE-LICENSE.md)和[用户协议](TERMS.md)。第三方车模单独授权，详见[车模署名与许可](THIRD_PARTY_NOTICES.md)。
