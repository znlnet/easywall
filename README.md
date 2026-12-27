# Easywall

本仓库基于 [jp1337/easywall](https://github.com/jp1337/easywall)。功能、配置和使用说明请查阅上游仓库。

## 本仓库的改动

- 增加已核验的简体中文翻译。语言菜单支持 English、Deutsch、Français 和简体中文。
- 双因素认证扫码后，验证器中的动态验证码条目会显示为 `easywall-<服务器 IP>`，方便区分不同服务器。
- 通过 GitHub Actions 构建并发布 `amd64` 和 `arm64` 的 Debian 安装包。一键脚本从本仓库下载并校验预编译包。

## 安装

以下命令适用于运行 systemd 的 Debian 和 Ubuntu（`amd64` 或 `arm64`）。

### 二进制安装

<<<<<<< HEAD
安装脚本需使用 `curl`，会自动安装本仓库最新正式发布的版本。
=======
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/img/screens/dashboard-dark.png">
  <img src="docs/assets/img/screens/dashboard-light.png" alt="The easywall dashboard: firewall status with acceptance state, pending changes and last apply; tiles counting TCP ports, UDP ports, blocklist, allowlist, custom rules and forwarding; and a recent-activity list.">
</picture>

## The idea

Editing a rule changes nothing. Applying it changes everything — for 120 seconds.
If the new rules cut your connection you cannot click Confirm, and *not* confirming
is what brings the old rules back.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/apply-flow-dark.svg">
  <img src="docs/assets/diagrams/apply-flow-light.svg" alt="State machine: editing leads to Staged, applying leads to Live, confirming within the window leads to Confirmed, and letting the window expire leads to Rolled back, from where the staged edits are still available.">
</picture>

## Architecture

Two processes. The one exposed to the network has no access to the kernel or to root's files.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/architecture-dark.svg">
  <img src="docs/assets/diagrams/architecture-light.svg" alt="Browser talks HTTPS to easywall-web, which runs unprivileged; easywall-web talks typed JSON over a Unix socket to easywall-core, which runs as root and speaks netlink to the nftables table inet easywall.">
</picture>

A complete rewrite of the original easywall — Python, Flask, `iptables` via
subprocess — which was archived in 2022 after a CVE. Both root causes are gone:
the privileges live in a different process, and the apply path builds Go structs
instead of a command line. [How it works →](https://easywall-project.org/architecture/)

## Install

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/install-choice-dark.svg">
  <img src="docs/assets/diagrams/install-choice-light.svg" alt="Decision tree: just looking leads to demo mode; Debian or Ubuntu leads to the .deb package; already running containers leads to Docker; otherwise build from source.">
</picture>
>>>>>>> 9bb500e1c468a3334e3254d58079e7d843cd453c

```bash
curl -fsSL https://raw.githubusercontent.com/znlnet/easywall/main/install.sh -o easywall-install.sh && bash easywall-install.sh
```

### 源码安装

先安装 Go 1.27+，并确保 `go` 在 `PATH` 中。

```bash
sudo apt-get update
sudo apt-get install -y git build-essential debhelper
git clone https://github.com/znlnet/easywall.git
cd easywall
DEB_BUILD_OPTIONS=nocheck dpkg-buildpackage -us -uc -b -d &&
  sudo apt install "$(dirname "$PWD")/easywall_$(dpkg-parsechangelog --show-field Version)_$(dpkg --print-architecture).deb"
```
