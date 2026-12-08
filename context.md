### 2026-12-07 18:41:20
- **修改原因**：为 Easywall 的 Web 管理界面提供简体中文。
- **涉及文件**：[`CONTRIBUTING.md`, `README.md`, `docs/_docs/configuration.md`, `docs/_docs/contributing.md`, `docs/_docs/index.md`, `docs/index.md`, `docs/schemas/web.schema.json`, `internal/web/i18n_docs_test.go`, `locales/status.json`, `locales/zh.json`]
- **具体变更**：新增 934 个简体中文界面词条，纳入语言切换和配置校验，同步更新语言列表及测试，译文状态标记为待校对。

### 2026-12-07 18:41:20
- **修改原因**：便于在验证器中区分多台 Easywall 服务器的动态验证码条目。
- **涉及文件**：[`internal/web/handler_2fa.go`, `internal/web/handler_firstrun.go`, `internal/web/totp.go`, `internal/web/totp_test.go`]
- **具体变更**：首次设置和密码页生成的二维码使用 easywall-服务器IP 作为发行方和标签前缀，覆盖 IPv4、IPv6 和域名访问场景，保留既有验证码验证流程。

### 2026-12-07 18:50:21
- **修改原因**：通过一键安装脚本安装自己仓库中的 Easywall 版本。
- **涉及文件**：[`install.sh`, `README.md`, `docs/_docs/installation/debian.md`]
- **具体变更**：新增 Debian 和 Ubuntu 安装脚本，从 znlnet/easywall 的 main 分支下载源码，校验构建所用的 Go 工具链，使用现有 Debian 打包流程安装或更新，并同步安装文档。

### 2026-12-07 23:32:31
- **修改原因**：让 GitHub Actions 构建和发布预编译安装包，服务器通过一键脚本直接安装。
- **涉及文件**：[`.github/workflows/release.yml`, `install.sh`, `README.md`, `docs/_docs/installation/debian.md`]
- **具体变更**：为 znlnet/easywall 增加手动发布入口，沿用标签发布和 Build、Test、Security 门禁，在两个架构都构建成功后发布 .deb 与 SHA-256 清单。安装脚本改为从本仓库的同一个发布版本下载、校验并安装预编译包。

### 2026-12-08 07:52:01
- **修改原因**：首次运行 Release 时，两种架构的包构建成功，但发布任务随跳过的 GoReleaser 一同跳过。
- **涉及文件**：[`.github/workflows/release.yml`]
- **具体变更**：发布任务显式检查版本校验、Debian 构建和取消状态，在 znlnet/easywall 的前置检查均通过时发布安装包。

### 2026-12-08 08:11:54
- **修改原因**：用户已核验简体中文译文，需要从语言菜单移除待核验标记并更新版本。
- **涉及文件**：[`locales/status.json`, `README.md`, `internal/shared/version.go`, `debian/changelog`, `CHANGELOG.md`, `docs/_config.yml`, `docs/_docs/changelog.md`]
- **具体变更**：将简体中文状态设为已核验并更新文档，统一应用、Debian 安装包和文档版本为 2.30.1。

### 2026-12-08 08:20:07
- **修改原因**：Debian 更新日志的签名触发仓库个人邮箱检查。
- **涉及文件**：[`debian/changelog`]
- **具体变更**：将 2.30.1 更新日志的签名改为仓库维护者的 GitHub noreply 地址。

### 2026-12-08 09:21:20
- **修改原因**：按要求精简 README，让读者直接找到上游来源、本仓库改动及两种安装命令。
- **涉及文件**：[`README.md`, `internal/shared/go_version_test.go`, `renovate.json`, `docs-tech/dependencies.md`]
- **具体变更**：移除 README 中的徽章和展开说明，保留上游链接、改动清单以及从预编译包或源码安装的步骤。同步更新 Go 版本检查和 Renovate 规则，继续跟踪源码安装所需的 Go 版本。
