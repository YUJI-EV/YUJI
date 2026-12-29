[简体中文](README.md) · [Website](http://120.77.24.160:18000/) · [NAS](docs/nas.md) · [Support](SUPPORT.md)

# YUJI · A read-only companion for Xiaomi EV owners

Review a drive, see where charging slows down and compare daily distance with energy use. YUJI is independent of Xiaomi and other automakers. It cannot control the vehicle. Use only vehicles you own or are authorized to access. Never interact while driving. Rely on the vehicle instruments for safety information.

**[Join the first YUJI owner trial](https://github.com/YUJI-EV/YUJI/blob/main/docs/trial.md#yuji-owner-trial)** · Already self-hosting? You’re welcome too. For cloud hosting, register your interest or try the local demo for now.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/journey-dark.webp">
  <img src="assets/journey-light.webp" width="100%" alt="YUJI vehicle dashboard with sample battery, range and tire pressure">
</picture>

Try the local demo on supported clients without signing in. Get [iOS 18+](https://apps.apple.com/us/app/id6844542925), [TestFlight](https://testflight.apple.com/join/ywDWHKna) where available, or [Android 10+](http://120.77.24.160:18000/download#android). Verify the distribution source before installing. The website currently uses HTTP. Keep credentials off plain HTTP pages.

## Run your own dashboard

Personal, non-commercial self-hosting is **free**. Supply your own hardware and network. [Optional managed hosting](http://120.77.24.160:18000/docs#cloud) is **free for a limited time** with an activation code, subject to the space expiry and existing terms.

For a fresh Linux amd64 or arm64 host with Git, OpenSSL, Docker and Compose v2.20+ with `--wait`, check that the project name `yuji-home` is unused. Review the [installer](scripts/install.sh) and [Compose file](deploy/docker-compose.yml).

### GitHub Releases · v1.0.3

Choose **one** installation method. Once [v1.0.3](https://github.com/YUJI-EV/YUJI/releases/tag/v1.0.3) is published, verify that you trust the official repository and tag. Use a new private directory, local Docker, curl and sha256sum. No login or token is required.

```sh
git clone --branch v1.0.3 --single-branch https://github.com/YUJI-EV/YUJI.git YUJI-1.0.3 && cd YUJI-1.0.3 && sh scripts/install-release.sh
```

The [Release installer](scripts/install-release.sh) verifies the SHA-256, platform and image ID. **The distribution tag is `yuji-server:1.0.3`. The service reports 1.0.0.** The download contains only the application. Docker pulls digest-pinned PostgreSQL 16 separately from Docker Hub. See [Release limits, backup and recovery](docs/operations.md#github-releases-v103).

### GHCR stable · v1.0.1

```sh
git clone https://github.com/YUJI-EV/YUJI.git
cd YUJI
sh scripts/install.sh --registry ghcr \
  --image ghcr.io/edisonluc/yuji-server:v1.0.1@sha256:217177cbab7f38f786e2c89dbbac8a53ea12d656c154e9265d993c84fa866c4f
```

### First visit

Open [the local dashboard](http://127.0.0.1:7078/) on the host, set a strong password and follow the owner authorization flow. For phones, configure a private network or trusted HTTPS first. Use a one-time pairing code from Settings on supported versions. Android pairing may require the publisher's verified signing fingerprint. Never disable verification.

Keep an encrypted copy of `deploy/.env` separate from the data. The [operations guide](docs/operations.md) covers cold backup, upgrades and recovery. Keep reports free of personal data, addresses, logs, screenshots and credentials. Report vulnerabilities [privately](SECURITY.md).

The server image is proprietary. Free self-hosting does not grant an open-source license. See [image license](PROPRIETARY-IMAGE-LICENSE.md), [terms](TERMS.md) and [privacy policy](PRIVACY.md), including Android direct-download telemetry and optional network services. Third-party vehicle models are licensed separately. See [model credits and license](THIRD_PARTY_NOTICES.md).
