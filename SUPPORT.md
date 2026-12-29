# 常见问题

[首页](README.md) · [NAS](docs/nas.md) · [维护与恢复](docs/operations.md)

### 安装卡在哪一步？

GitHub Release 新装失败请保留现场，检查 GitHub Releases 和 Docker Hub 的 HTTPS 访问，按[对应渠道](docs/operations.md#github-releases-v103)维护。以下重跑安装脚本的步骤仅适用于 GHCR。

在 `deploy` 中运行 `docker compose config -q` 检查配置，`docker compose config --images` 核对两项镜像，再用 `docker compose ps -a` 区分下载、启动和健康状态。直接执行不带参数的 `config` 可能显示密钥。

- 拉取失败时确认 CPU 架构、系统时间、DNS 和主机到 GHCR、Docker Hub 的 HTTPS 连接。遇到匿名限流请稍后重试。镜像不可用时先用客户端本地演示，或保留已验证的现有部署。
- 数据库未就绪时检查磁盘、卷权限和原配置是否匹配。旧卷不能靠重填密码初始化。主密钥遗失时请先找回原备份。
- 端口冲突时修改 `deploy/.env` 的 `YUJI_PORT`，回仓库根目录重跑 `sh scripts/install.sh up`。不要停止其他项目。
- 同机访问默认端口可用 `curl -fsS -o /dev/null http://127.0.0.1:7078/health/ready` 检查就绪状态。若改过绑定，请换成实际可信入口。

### 网页能看，手机无法配对？

先在手机浏览器验证同一服务地址可达，并核对[可信网络设置](docs/nas.md)、时间、证书和客户端版本。配对码失效就重新签发，旧设备不用时及时撤销。丢失登录态时检查 HTTPS 和 Secure Cookie 配置是否一致。

Android 下载与服务端硬件注册是两件事。模板默认不填 `YUJI_ANDROID_CERT_SHA256`，可能无法启用 Android 注册。仅当发布方提供与安装版本匹配的可信官方签名指纹，且服务端支持时，才在本机配置后重启。缺少条件时先用车主网页或本地演示，保留严格验证。

### 反馈需要提供什么？

先在本地排查，只选平台、步骤、现象和复现频率。[填写故障表单](https://github.com/YUJI-EV/YUJI/issues/new?template=problem.yml)需要登录 GitHub。标题、正文和评论均公开，请勿上传文件、截图、日志、地址、身份信息或车辆数据。安全问题请按[安全政策](SECURITY.md)私下报告。
