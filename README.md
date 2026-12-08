# Easywall

本仓库基于 [jp1337/easywall](https://github.com/jp1337/easywall)。功能、配置和使用说明请查阅上游仓库。

## 本仓库的改动

- 增加已核验的简体中文翻译。语言菜单支持 English、Deutsch、Français 和简体中文。
- 双因素认证扫码后，验证器中的动态验证码条目会显示为 `easywall-<服务器 IP>`，方便区分不同服务器。
- 通过 GitHub Actions 构建并发布 `amd64` 和 `arm64` 的 Debian 安装包。一键脚本从本仓库下载并校验预编译包。

## 安装

以下命令适用于运行 systemd 的 Debian 和 Ubuntu（`amd64` 或 `arm64`）。

### 二进制安装

安装脚本需使用 `curl`，会自动安装本仓库最新正式发布的版本。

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
