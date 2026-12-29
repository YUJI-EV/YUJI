# 隐私政策 / Privacy Policy

- **适用产品 / Product**：驭迹（YUJI）iOS / Android 客户端、自托管服务端及可选云托管（`com.luchong.yuji`）
- **生效日期 / Effective Date**：2026-12-24
- **修订日期 / Last Revised**：2026-12-26
- **联系邮箱 / Support Email**：[查看原文所列邮箱 / Published contact](docs/operations.md#政策联系邮箱)

---

## 一、核心隐私承诺（Core Commitment）

演示使用本机样例，无需车主登录或连接车辆服务。Android 直装版在同意本政策后，即使在演示中也可能联网检查更新和发送运行遥测。配对自托管实例时，车辆和授权数据由您管理的服务端处理和保存。您也可以通过托管管理网页或支持开通的 iOS、Android 版本选择云端空间。入口与功能因平台、渠道和版本而异。自托管完全免费，硬件和网络自备。云托管限时免费，按激活码、空间实际有效期及已有约定执行，不自动扣款。只有选择云托管，才会由托管服务处理和保存以下车辆及绑定数据。iOS 不使用这些数据进行广告或跨应用跟踪。Android 专属网络行为见下文。

## 二、数据存储与流转边界

1. **车辆业务**。配对后，客户端从您选择的自托管实例或托管空间读取车况、行程、充电和统计数据，并在本机缓存部分记录。车辆位置和行程轨迹来自车辆上报的数据。自托管实例将这些记录保存在您管理的 PostgreSQL 数据库中。
2. **受控只读 AI 数据简评**：客户端本身不直连任何第三方人工智能或大模型服务。在个人自托管服务端网页版开启「只读 AI 数据简评」功能时，您自托管的服务端实例会向您已绑定的上游车联 AI 服务发送对应的**车辆标识（Vehicle ID）与脱敏统计指标数据**（已剥离真实地名、车牌号与登录密码）以生成简短能耗与车况解读并持久化缓存；您可随时在自托管网页端「设置」中一键关闭该功能并清空缓存。
3. **Android 可选底图**。打开行程地图且已配置天地图时，客户端通过 HTTPS 向天地图请求瓦片。服务方可见公网 IP、所查看区域的瓦片坐标和层级（`x/y/z`），以及地图服务的 Key 和 Referer。请求不包含车主账号、PAT、VIN、车牌或完整轨迹点列。离线、未配置或加载失败时，客户端可在本机绘制路线。主动打开外部导航时，所选地图应用可收到目的地坐标和地点名称。
4. **Android 直装版更新与运行遥测**。同意本政策后，演示与配对模式都可能访问驭迹官方升级服务。启动、前台定期复查或手动检查时，应用请求 `/android/version.json` 并核验清单签名。选择下载后，应用核对同源 APK 的 SHA-256 和签名证书，再交由系统安装。当前更新与遥测使用未加密的 HTTP，服务端可见公网 IP。
5. **直装版事件关联**。为发布版本和排查兼容性，应用向同一服务发送随机安装 ID，可关联同一次安装内的事件。内容还包括渠道、版本、品牌型号、系统、连接模式、硬件证明安全级别、启动和升级事件，以及适用时的目标版本、指令序号、错误代码与崩溃时的代码位置。更新包下载、校验或提交安装失败时，可能附带异常消息的前 120 个字符。遥测载荷不设采集账号、令牌（含 PAT）、车辆信息（含 VIN 和车牌）、单点位置、行程轨迹或自托管地址的字段。Android 商店版不含上述更新、安装和遥测模块。
6. **本机凭据和缓存**。iOS 将个人访问令牌（PAT）保存在系统钥匙串。Android 使用 AndroidKeyStore 管理的本机 AES 密钥，以 AES-GCM 加密 PAT 和实例地址，将密文保存在应用私有存储中，并排除系统云备份。Android 会记住云服务地址，按所选服务要求提交设备公钥和证明证书链。您可在「我的」中断开连接并清空本机凭据与车辆缓存，服务端记录仍保留。

## 三、可选云托管（iOS / Android / 网页）

- **开通与授权**。支持原生开通的版本可手填服务地址、沿用已有空间或通过激活链接预填。提交激活码前请核对服务地址。公网云托管要求可信 HTTPS。内网或自托管使用 HTTP 时，凭据和数据可能以明文传输，请确认风险。托管服务核验激活码（兑换码），已绑定空间可能另需手机号后四位或恢复码。输入的车主账号（可能为手机号、邮箱或上游账号 ID）、密码、短信验证码、所选设备标识与车辆经托管服务用于上游核验和绑定。短信绑定完成后，服务按空间加密保存上游绑定凭据、授权关联账号和设备标识，并保存掩码账号与核验所需指纹。用户主动粘贴的取码文本在本机提取设备标识，仅提交选中的标识，不发送粘贴原文。绑定与管理会话有时效。Android 原生向导仅在内存中保留管理会话，退出时尝试注销。正常短信授权流程不持久化所填密码或验证码。
- **同步、存储与用途**。绑定后，托管服务根据上游可用权限获取并保存车辆标识、车型、昵称、车况、车辆精确位置与行程轨迹、行程时间与能耗、充电、辅助驾驶及其他车辆观测，用于只读展示、同步、统计、回顾和车主导出。记录通过托管空间及车辆绑定关联；配对令牌摘要、设备证明记录和来源 IP 用于认证、限流和安全运维审计。手机寻车定位在本机计算，与托管的车辆位置不同。
- **访问与处理方**。托管服务隔离各空间的数据，业务读取需要对应授权。云基础设施服务承载托管应用及其存储，车企上游提供认证与车辆数据。常规平台控制台仅提供有限的脱敏摘要和运行状态；获授权人员可为必要维护处理相关基础设施。获许可且启用只读 AI 简评时，相应服务端会将车辆标识及筛选后的统计数据送交车企上游生成并缓存简评，可在服务设置关闭。用户主动打开外部地图时，所选车辆位置可交给地图应用。
- **留存、导出和删除**。App 的断开连接会清理本机令牌与缓存。撤销设备会停用相应访问权限。要导出或删除托管数据，请打开服务的管理网页（/connect），核验后下载 JSON 逻辑备份，或在空间管理区选择永久删除并输入该空间编号确认。销毁撤销访问并清除在线业务数据和服务端相关导出；防复用记录以及必要的安全审计仍可保留，备份按其生命周期清理。已下载的副本由持有人管理。可通过本政策的联系邮箱申请查阅、更正、删除或撤回授权方面的协助。自托管记录和备份由您自行管理。

## 四、系统权限说明

- **相机权限（Camera）**：仅在您主动扫描支持的网页配对二维码时使用相机，在本机识别配对信息。可扫描自托管或云托管网页的二维码，具体取决于版本能力。画面不保存、不上传。Android 也可手动粘贴网页生成的配对链接，无需相机权限。此操作用于连接服务，与授权时粘贴文本提取设备标识不同。
- **iOS 手机定位**。打开寻车页面并允许「使用 App 期间」定位后，App 在手机上计算您与车辆的直线距离和相对方位。App 不在后台跟踪您，也不上传手机位置。
- **iOS 相册**。仅在您主动保存生成的海报、画册、实况照片或视频时写入相册。
- **Android 手机定位**。App 不申请系统定位权限，也不读取手机位置。查看车辆位置和行程轨迹无需开启手机定位。
- **Android 桌面与通知**。支持这些功能的版本会保存本机快照。桌面组件可能显示昵称、电量、续航、充电状态和同步时间，可自行移除。通知默认关闭，启用时按需申请权限。停车时长、车位备注和充电状态可能在锁屏可见，可在系统设置中关闭通知。组件与通知不在后台轮询车况，临时离线时可能显示上次数据。
- **Android 保存与分享**。支持的版本在本机生成分享图和年度回顾视频。仅在您主动选择「保存到相册」时，应用才会将图片或视频写入相册。票根脱敏后仍可能保留路线形状，年度回顾可另选隐藏地名。分享前请检查预览和接收应用。选择系统分享会向接收应用临时授予文件读取权限。断开服务不会删除已保存到相册的成品或接收应用保存的副本。
- **本地网络权限（Local Network）**：仅用于连接您部署在家庭局域网或私有组网内的自托管服务端实例。

## 五、联系我们

如主动发送邮件，收件方会收到您的邮箱地址和来信内容，用于处理您的请求。请勿发送密码、验证码、账号凭据、VIN、轨迹或设备 ID。

如对本隐私政策或数据处理边界有任何疑问，请发送邮件至：[查看原文所列邮箱 / Published contact](docs/operations.md#政策联系邮箱)。

---

## English Version (For App Store Review & International Users)

### 1. Demo, Self-Hosting and Optional Hosted Service
The demo uses local sample data without an owner login or vehicle connection. After consent, direct-install Android builds may still go online to check for updates and send operational telemetry in demo mode. With a self-hosted instance, the server you manage processes and stores authorization and vehicle data. You may also use the hosted management page or a compatible iOS or Android build to set up a hosted space. Availability varies by platform, channel and version. Self-hosting is free with your own hardware and network. Optional hosting is free for a limited time under your activation code, space validity period and existing terms. There are no automatic charges. The hosted processing described below applies when you choose that service. iOS does not use this data for advertising or cross-app tracking. Android-specific network activity is described separately.

### 2. Vehicle Data, Network Requests and Local Storage
- **Vehicle data**. The app requests vehicle status, trips, charging records and statistics from your paired self-hosted instance or hosted space and caches some records on your device. Vehicle locations and trip routes come from data reported by the vehicle. Your self-hosted instance stores these records in your PostgreSQL database.
- **Controlled Read-Only AI Summaries**: The mobile client never communicates directly with any third-party AI service. If read-only AI summaries are enabled on your self-hosted server, it can send the associated **vehicle identifier and anonymized statistical metrics** (stripping real place names, license plates, and passwords) to your bound upstream vehicle AI endpoint to generate brief efficiency notes. You can disable this feature and purge cached summaries at any time on your server.
- **Optional Android maps**. Opening a trip map with Tianditu configured requests tiles directly from Tianditu over HTTPS. The service receives your public IP address, the viewed tile coordinates and zoom level (`x/y/z`), the map service key and the Referer. The app sends no account, PAT, VIN, license plate or full GPS track in these requests. The app can draw the route locally when tiles are unavailable. If you open external navigation, your chosen map app may receive the destination coordinates and place name.
- **Direct-install Android updates and operational telemetry**. After consent, both demo and paired modes may contact the official update service. At startup, on periodic foreground checks or on manual checks, the app requests `/android/version.json` and verifies its signature. If you choose to download an update, it verifies the same-origin APK’s SHA-256 and signing certificate before opening the system installer. Updates and telemetry currently use unencrypted HTTP. The service sees your public IP address.
- **Event correlation in direct builds**. To distribute releases and investigate compatibility issues, the app sends the same service a random installation ID that can link events within one installation. Other fields include channel, version, device brand and model, OS, connection mode, attestation security level, startup and update events and, where applicable, target version, directive sequence number, error codes and the location in the code where a crash occurred. If downloading, verifying or submitting an update for installation fails, the first 120 characters of the exception message may be included. The telemetry payload has no fields for collecting accounts, tokens including PATs, vehicle information including VINs and license plates, individual location points, trip routes or self-hosted addresses. Android store builds omit these update, installation and telemetry modules.
- **Local credentials**. iOS stores your personal access token (PAT) in Keychain. Android encrypts the PAT and server address with an AES-GCM key managed by Android Keystore. The ciphertext stays in private app storage excluded from cloud backups. Android remembers the cloud service address and submits a device public key and attestation certificate chain as required by the selected service. Disconnecting in **Me** clears local credentials and vehicle caches but leaves server records intact.

### 3. Optional Hosted Service (iOS / Android / Web)

- **Setup and authorization.** Supported builds let you enter an address, reuse an existing space or prefill details from an activation link. Verify the service address before submitting the code. Public cloud connections require trusted HTTPS. Consider the risk of sending credentials and data in cleartext over HTTP, even on private networks or self-hosted instances. The hosted service verifies an activation (redemption) code. An existing space may also require the last four digits of the verified phone number or a recovery code. The vehicle account (which may be a phone number, email address or provider account ID), password, SMS code, selected device identifier and selected vehicles are processed through the hosted service for provider verification and binding. After SMS binding, the service stores encrypted upstream credentials, an associated account and device identifier, and retains a masked account and verification fingerprints. Text voluntarily pasted to extract a device identifier is processed on-device. Only the selected identifier is sent. Setup and management sessions expire. The Android setup wizard keeps the management session in memory and attempts to sign out on exit. The ordinary SMS binding flow does not store the entered password or code persistently.
- **Sync, storage and purposes.** Within the authorization available from the vehicle provider, the service receives and stores vehicle identifiers, model and nickname, vehicle status, precise vehicle locations and trip routes, trip times and energy use, charging, driver-assistance records and other vehicle observations. These support read-only views, synchronization, statistics, reviews and owner exports. Records are associated through the hosted space and vehicle binding. Pairing token digests, device attestation records and source IP addresses support authentication, rate limiting and security audits. Phone location for Find My Car is computed on-device and is separate from hosted vehicle location.
- **Access and providers.** Hosted spaces are isolated, with access restricted to the applicable authorization. Cloud infrastructure providers host the service and its storage. The vehicle provider processes authentication and supplies vehicle data. The routine operator console provides limited, redacted summaries and operational status; authorized personnel may handle infrastructure as needed for maintenance. When permitted and enabled, the connected server can send a vehicle identifier and selected statistical data to the vehicle provider to generate and cache a read-only AI summary. You can turn this feature off in service settings. If you choose to open an external map app, the selected vehicle location may be passed to it.
- **Retention, export and deletion.** Disconnecting the app clears local credentials and caches. Revoking a paired device removes its access. To export or delete hosted data, open the service management page (/connect), verify the space, then download a logical JSON backup or select permanent deletion and enter the space identifier to confirm. Deletion revokes access and removes live business records and associated server exports. Necessary security audit and identifier retirement records may remain, and backups are removed according to their lifecycle. Copies you download remain under your control. Contact us below for help with access, correction, deletion or withdrawing authorization. You manage your own self-hosted records and backups.

### 4. System Permissions
- **Camera**: The camera is used only when you choose to scan a supported web pairing QR code. Depending on the app version, this can be a self-hosted or hosted service page. Recognition takes place on-device. No images or video frames are saved or transmitted. On Android, you can also paste the pairing link generated by the web page without granting camera access. This connects the app to the service and is separate from pasting text to extract a device identifier during authorization.
- **Phone location on iOS**. When you open Find My Car and allow location access while using the app, it calculates the distance and bearing to your vehicle on your phone. The app does not track you in the background or upload your phone’s location.
- **Photo library on iOS**. The app saves generated posters, review pages, Live Photos or videos to your library when you choose to save them.
- **Phone location on Android**. The app does not request system location permissions or read your phone’s location. You can view vehicle locations and trip routes with phone location services turned off.
- **Android widgets and notifications**. Supporting versions keep a local snapshot. Home screen widgets may show your vehicle nickname, battery level, range, charging status and sync time. You can remove them. Notifications are off by default. The app requests permission as needed when you enable them. Parking duration, parking notes and charging status may appear on your lock screen. You can disable notifications in system settings. Widgets and notifications do not poll vehicle data in the background and may display the last snapshot while offline.
- **Saving and sharing on Android**. Supporting versions generate share images and annual review videos on-device. The app writes images or videos to your gallery only when you choose to save them there. A redacted trip ticket may still show the route shape. Annual reviews have a separate option to hide place names. Check the preview and recipient app before sharing. System sharing gives the receiving app temporary read access to the file. Disconnecting does not delete gallery exports or copies saved by receiving apps.
- **Local Network**: Used solely to reach your self-hosted server instance deployed on your home LAN or private mesh network.

### 5. Contact
If you email us, the recipient receives your email address and message to handle your request. Do not send passwords, verification codes, account credentials, VINs, routes or device IDs.

For any privacy questions or support inquiries, please contact the developer at **[查看原文所列邮箱 / Published contact](docs/operations.md#政策联系邮箱)**.
