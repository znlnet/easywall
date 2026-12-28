# Easywall

本仓库基于 [jp1337/easywall](https://github.com/jp1337/easywall)。功能、配置和使用说明请查阅上游仓库。

## 本仓库的改动

- 增加已核验的简体中文翻译。语言菜单支持 English、Deutsch、Français 和简体中文。
- 双因素认证扫码后，验证器中的动态验证码条目会显示为 `easywall-<服务器 IP>`，方便区分不同服务器。
- 通过 GitHub Actions 构建并发布 `amd64` 和 `arm64` 的 Debian 安装包。一键脚本从本仓库下载并校验预编译包。
- 提供 Debian 安装包的卸载脚本，可保留配置和数据，或按需彻底清除。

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

## 卸载

适用于通过 `.deb`（包括上述二进制及源码安装方式）安装、运行 systemd 的 Debian 和 Ubuntu，不适用于 Docker 或旧 Python 版。

> [!WARNING]
> 卸载会停止 Easywall 服务并移除其防火墙规则。请先确认备用防火墙和独立服务器控制台可用，并备份重要配置；不要仅依赖当前 SSH 会话。

下载脚本：

```bash
curl -fsSL https://raw.githubusercontent.com/znlnet/easywall/main/uninstall.sh -o easywall-uninstall.sh
```

先预检查，再卸载（默认保留配置、认证信息、规则数据和日志，便于重新安装）：

```bash
sudo bash easywall-uninstall.sh --dry-run
sudo bash easywall-uninstall.sh
```

确认不再需要原有数据时，可彻底清除：

```bash
sudo bash easywall-uninstall.sh --purge
```

- `--dry-run`：只预检查并显示计划，不修改系统；可与 `--purge` 一起使用。
- `--purge`：通过 Debian 包管理器清除配置、证书、认证信息、规则数据和日志。此操作不可恢复。
- `--yes`：显式跳过交互确认，适用于已确认风险的自动化场景。

脚本仅删除 Easywall 专属的 `table inet easywall`，不会全局清空 nftables、卸载其他依赖或删除系统用户和用户组。若没有已安装的 Debian 包（包括仅剩 `config-files` 的情况），脚本不会停止其他安装方式的同名服务或删除同名规则表。若已经迁移至 Docker / 手工安装，或卸载后规则清理失败，请先确认服务、规则表和数据目录的归属；不要对其他安装方式共用的数据目录执行 `--purge`。

开发者可在未安装 Easywall 的 Linux 测试环境中运行 `bash scripts/test-uninstall.sh`，通过模拟包管理器、服务及防火墙命令验证卸载逻辑，不修改主机状态。
