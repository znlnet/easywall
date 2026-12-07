<p align="center">
  <img src="web/static/icon.svg" alt="" width="88" height="88">
</p>

<h1 align="center">easywall</h1>

<p align="center"><em>你的防火墙。你的规则。没有意外。</em></p>

<!-- 整套徽章来自同一家服务，因此字形、字体和图标风格是统一的。三个状态徽章按
     名称读取工作流；版本、许可证和 Go 徽章读取仓库和 go.mod，所以它们不会像手写
     的版本号那样和事实脱节。徽章指向本仓库 —— 本仓库就是自己发布的对象。
     上游还有一枚覆盖率徽章；本仓库没有接 Codecov，因此不再放一枚永远显示
     “unknown”的徽章。 -->
<p align="center">
  <a href="https://github.com/znlnet/easywall/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/znlnet/easywall/test.yml?branch=main&label=tests&logo=github&logoColor=white" alt="Tests"></a>
  <a href="https://github.com/znlnet/easywall/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/znlnet/easywall/build.yml?branch=main&label=build&logo=github&logoColor=white" alt="Build"></a>
  <a href="https://github.com/znlnet/easywall/actions/workflows/security.yml"><img src="https://img.shields.io/github/actions/workflow/status/znlnet/easywall/security.yml?branch=main&label=security&logo=github&logoColor=white" alt="Security"></a>
  <a href="https://github.com/znlnet/easywall/actions/workflows/docs.yml"><img src="https://img.shields.io/github/actions/workflow/status/znlnet/easywall/docs.yml?branch=main&label=docs&logo=github&logoColor=white" alt="Docs"></a>
</p>

<p align="center">
  <a href="https://github.com/znlnet/easywall/releases/latest"><img src="https://img.shields.io/github/v/release/znlnet/easywall?logo=github&logoColor=white&label=release" alt="Latest release"></a>
  <a href="https://go.dev"><img src="https://img.shields.io/github/go-mod/go-version/znlnet/easywall?logo=go&logoColor=white&label=go" alt="Go version"></a>
  <a href="https://www.gnu.org/licenses/gpl-3.0"><img src="https://img.shields.io/github/license/znlnet/easywall?logo=opensourceinitiative&logoColor=white&label=license&color=blue" alt="GPL-3.0"></a>
  <a href="https://discord.gg/3zJMvChvUA"><img src="https://img.shields.io/badge/discord-join-5865F2?logo=discord&logoColor=white" alt="Discord"></a>
  <a href="https://ko-fi.com/jp1337"><img src="https://img.shields.io/badge/ko--fi-support-13C3FF?logo=kofi&logoColor=white" alt="Support on Ko-fi"></a>
</p>

<p align="center">
  <a href="https://demo.easywall-project.org"><strong>在线演示</strong></a> ·
  <a href="https://easywall-project.org"><strong>上游文档</strong></a> ·
  <a href="CHANGELOG.md">更新日志</a>
</p>

nftables 之上的一层 Web 界面，它不会把你锁在门外：**每一次应用都会自动回滚，除非你确认它。**

## 关于本仓库

本仓库 [`znlnet/easywall`](https://github.com/znlnet/easywall) 是上游
[`jp1337/easywall`](https://github.com/jp1337/easywall) 的一个克隆（fork），
在**保留上游全部功能**的前提下，增加了简体中文支持，以及一套从本仓库构建、安装的
方式。上游的代码、设计与全部守卫测试原样保留；下面是两者之间全部有意的差别。

| | |
|---|---|
| **简体中文界面** | `locales/zh.json` 与 `en.json` 的键集完全一致：没有缺失的键、没有多余的键、没有空字符串、没有重复 id。七个条目有意与英文相同，因为它们是协议名（`ports_udp`、`ports_tcp`、`settings_docker`、`settings_ipv6`、`port_range_hint`、`blocked_detail_ttl`、`firstrun_ipv6`）。语言选择器像对待其他语言一样提供它，登录之前也能切换；`locales/status.json` 把它标为 `reviewed: false`，覆盖率报告会统计它，而不是把它藏起来 |
| **面向本仓库的安装** | [`install.sh`](install.sh) 从本仓库的 GitHub Releases 下载预编译的 `.deb`，按架构校验并用 APT 安装。支持运行 systemd 的 Debian 和 Ubuntu（`amd64`、`arm64`）。安装文档见 [Debian 与 Ubuntu](docs/_docs/installation/debian.md) |
| **TOTP 带上主机名** | 注册用的 URI 现在写出主机（`easywall-<host>`），因此同一个验证器 App 里的两台 easywall 不会再产生两个无法区分、互相覆盖的条目 |
| **自动发布 Debian 安装包** | `Build`、`Test` 和 `Security` 通过后，Release 工作流为两个架构构建安装包并发布校验清单。本仓库的 Debian 发布独立于文档部署和上游容器镜像发布 |

**关于上游。** 上游项目 `jp1337/easywall` 是原版 easywall（Python、Flask，通过
子进程调用 `iptables`）的完整重写；原版在 2022 年因一个 CVE 归档。上游的发布
（最新的 `v2.29.2`，2026-10-30）、文档站点 <https://easywall-project.org>、
在线演示 <https://demo.easywall-project.org> 以及安全报告渠道仍然是本仓库的来源
和参照；本仓库的 `v2.30.0` 就建立在 `v2.29.2` 之上。上游的许可证是 GPL-3.0，
本仓库同样如此，并保留上游的 `LICENSE`、提交记录与作者署名。这个 fork 的期待是
**保持可合并**：上游的改动可以随时取进来，这里只增加语言、安装方式和 CI 适配。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/img/screens/dashboard-dark.png">
  <img src="docs/assets/img/screens/dashboard-light.png" alt="easywall 仪表盘：防火墙状态与确认状态、待应用的改动和上一次应用；统计 TCP 端口、UDP 端口、黑名单、白名单、自定义规则和转发的卡片；以及最近活动列表。">
</picture>

## 设计理念

编辑一条规则不会改变任何东西。应用它才会改变一切 —— 持续 120 秒。
如果新规则切断了你的连接，你就无法点击确认，而*没有*确认正是旧规则回到原样的方式。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/apply-flow-dark.svg">
  <img src="docs/assets/diagrams/apply-flow-light.svg" alt="状态机：编辑进入“已暂存”，应用进入“已生效”，在窗口期内确认进入“已确认”，窗口过期未确认则“已回滚”，而暂存的编辑依然可用。">
</picture>

## 架构

两个进程。暴露在网络上的那个，没有任何值得被偷走的权限。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/architecture-dark.svg">
  <img src="docs/assets/diagrams/architecture-light.svg" alt="浏览器通过 HTTPS 访问以非特权身份运行的 easywall-web；easywall-web 通过 Unix socket 用带类型的 JSON 与以 root 运行的 easywall-core 通信，后者用 netlink 操作表 inet easywall。">
</picture>

[原版 easywall](https://github.com/jp1337/easywall) —— Python、Flask，通过子进程调用
`iptables` —— 在 2022 年因一个 CVE 归档，上游据此完整重写。两个根因都消失了：权限
被隔离在另一个进程里，应用路径构建的是 Go 结构体而不是一条命令行。
[它如何工作 →](https://easywall-project.org/architecture/)

## 安装

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/diagrams/install-choice-dark.svg">
  <img src="docs/assets/diagrams/install-choice-light.svg" alt="决策树：只是想看看就进入演示模式；使用 Debian 或 Ubuntu 就用 .deb 包；已经在用容器就用 Docker；否则从源码构建。">
</picture>

```bash
# Debian / Ubuntu with systemd — amd64 and arm64
curl -fsSL https://raw.githubusercontent.com/znlnet/easywall/main/install.sh -o easywall-install.sh && bash easywall-install.sh

# Docker
git clone https://github.com/znlnet/easywall.git && cd easywall && docker compose up -d

# From source — Go 1.27+, nftables
git clone https://github.com/znlnet/easywall.git && cd easywall
make build && sudo make install
sudo systemctl enable --now easywall-core easywall-web
```

一键脚本会安装本仓库最新正式发布的 Debian 包，无需在服务器上编译。再次运行可更新。

然后打开 `https://localhost:12227`。第一次访问会
[创建账户并暂存第一批规则](https://easywall-project.org/installation/first-run/)。

仓库维护者可在 GitHub Actions 的 **Release** 工作流中对 `main` 运行 **Run workflow**，
或推送与版本文件一致的 `vX.Y.Z` 标签。工作流会构建两个架构的 `.deb`，生成
`SHA256SUMS`，并把三份文件一起发布到 GitHub Releases。

## 你将得到

| | |
|---|---|
| **端口** | TCP 与 UDP，单个端口或区间，每条规则可单独处理 SSH 暴力破解 |
| **黑名单与白名单** | IPv4、IPv6 和 CIDR，先于任何端口规则被评估 |
| **防护模块** | 十二个，默认开启五个 —— 洪水、扫描、bogon、分片、广播/组播/任播 |
| **端口转发** | 带协议选择的 NAT 重定向 |
| **自定义规则** | 原始 nftables，应用前先做语法检查 |
| **导出 / 导入** | 整套规则以 JSON 形式搬运 |
| **审计日志** | 什么在什么时候被改过，一行一个 JSON 对象 |
| **与 Docker 共存** | 只拥有 `table inet easywall`，不碰别的 |
| **English、Deutsch、Français、简体中文** | 可在界面里随时切换，登录之前也能切换。语言可以是不完整的：缺失的条目回退英文，缺口会被报告而不是被隐藏 |
| **浅色与深色** | 跟随系统，也可手动切换；两套都做过对比度检查 |

## 技术构成

| | |
|---|---|
| Go 1.27, single binary | `go-chi/chi` · `html/template` |
| nftables via `google/nftables` | 规则走 netlink；只有自定义规则调用 `nft` |
| Argon2id | `golang.org/x/crypto`，每个口令 16 字节盐 |
| CSRF | `net/http.CrossOriginProtection`，Go 1.25 原生 |
| 设计系统 | [`DESIGN.md`](DESIGN.md) + Tailwind v4 —— 没有第三方 UI 库 |
| 字体 | Inter + JetBrains Mono，自托管，约 145 KB —— 断网也能正常工作 |
| CI | `govulncheck`、`gosec`、CodeQL、`-race`，以及针对真实内核的集成测试 |

## 获取帮助

| | |
|---|---|
| 有疑问，或哪里不太对 | [Discord](https://discord.gg/3zJMvChvUA) |
| 报 bug，或想要一个功能 | [本仓库的 issues](https://github.com/znlnet/easywall/issues) |
| 安全漏洞 | [Security advisory](https://github.com/znlnet/easywall/security/advisories/new) —— **不要**发到 Discord，也不要开公开 issue |

上游的功能问题同样可以给[上游仓库](https://github.com/jp1337/easywall/issues)提；
但只影响简体中文、本仓库安装脚本或这里 CI 的问题，请提到本仓库。

## 参与贡献

搭建环境、提交信息格式和评审清单见 [CONTRIBUTING.md](CONTRIBUTING.md)。
任何视觉上的改动，先过一遍 [`DESIGN.md`](DESIGN.md)。

安全问题：**不要**开公开 issue —— 使用
[GitHub Security Advisories](https://github.com/znlnet/easywall/security/advisories/new)。

## 许可证

GPL-3.0 —— 见 [LICENSE](LICENSE)。与上游
[jp1337/easywall](https://github.com/jp1337/easywall) 相同。
