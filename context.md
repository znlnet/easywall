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

### 2026-12-13 08:31:02
- **修改原因**：与上游正式版同步，并让面板及一键安装脚本统一使用本仓库的发布。
- **涉及文件**：[`.github/workflows/security.yml`, `.github/workflows/test.yml`, `CHANGELOG.md`, `Dockerfile`, `debian/changelog`, `docs/Gemfile`, `docs/_config.yml`, `docs/_docs/changelog.md`, `docs/_layouts/default.html`, `go.mod`, `go.sum`, `install.sh`, `internal/shared/version.go`, `internal/shared/version_test.go`, `package-lock.json`, `package.json`, `scripts/render-changelog.mjs`, `web/static/flags/ae.svg`, `web/static/flags/ai.svg`, `web/static/flags/ao.svg`, `web/static/flags/au.svg`, `web/static/flags/ba.svg`, `web/static/flags/bf.svg`, `web/static/flags/bj.svg`, `web/static/flags/bl.svg`, `web/static/flags/bm.svg`, `web/static/flags/bo.svg`, `web/static/flags/bs.svg`, `web/static/flags/bw.svg`, `web/static/flags/by.svg`, `web/static/flags/bz.svg`, `web/static/flags/cf.svg`, `web/static/flags/cg.svg`, `web/static/flags/ck.svg`, `web/static/flags/cn.svg`, `web/static/flags/co.svg`, `web/static/flags/cr.svg`, `web/static/flags/de.svg`, `web/static/flags/dj.svg`, `web/static/flags/dm.svg`, `web/static/flags/do.svg`, `web/static/flags/ec.svg`, `web/static/flags/ee.svg`, `web/static/flags/eg.svg`, `web/static/flags/er.svg`, `web/static/flags/es.svg`, `web/static/flags/et.svg`, `web/static/flags/fj.svg`, `web/static/flags/fk.svg`, `web/static/flags/fr.svg`, `web/static/flags/ga.svg`, `web/static/flags/gb.svg`, `web/static/flags/gf.svg`, `web/static/flags/gm.svg`, `web/static/flags/gn.svg`, `web/static/flags/gp.svg`, `web/static/flags/gt.svg`, `web/static/flags/gu.svg`, `web/static/flags/gy.svg`, `web/static/flags/hk.svg`, `web/static/flags/hn.svg`, `web/static/flags/hr.svg`, `web/static/flags/hu.svg`, `web/static/flags/ie.svg`, `web/static/flags/io.svg`, `web/static/flags/je.svg`, `web/static/flags/jm.svg`, `web/static/flags/jo.svg`, `web/static/flags/kg.svg`, `web/static/flags/km.svg`, `web/static/flags/kn.svg`, `web/static/flags/kp.svg`, `web/static/flags/kr.svg`, `web/static/flags/kw.svg`, `web/static/flags/ky.svg`, `web/static/flags/lb.svg`, `web/static/flags/lr.svg`, `web/static/flags/md.svg`, `web/static/flags/mf.svg`, `web/static/flags/mh.svg`, `web/static/flags/ml.svg`, `web/static/flags/mp.svg`, `web/static/flags/mr.svg`, `web/static/flags/ms.svg`, `web/static/flags/my.svg`, `web/static/flags/mz.svg`, `web/static/flags/na.svg`, `web/static/flags/nc.svg`, `web/static/flags/ni.svg`, `web/static/flags/no.svg`, `web/static/flags/np.svg`, `web/static/flags/nu.svg`, `web/static/flags/nz.svg`, `web/static/flags/om.svg`, `web/static/flags/pa.svg`, `web/static/flags/pe.svg`, `web/static/flags/pg.svg`, `web/static/flags/pk.svg`, `web/static/flags/pm.svg`, `web/static/flags/ps.svg`, `web/static/flags/re.svg`, `web/static/flags/ro.svg`, `web/static/flags/sb.svg`, `web/static/flags/sd.svg`, `web/static/flags/sg.svg`, `web/static/flags/sl.svg`, `web/static/flags/sn.svg`, `web/static/flags/ss.svg`, `web/static/flags/sy.svg`, `web/static/flags/tc.svg`, `web/static/flags/tg.svg`, `web/static/flags/tr.svg`, `web/static/flags/tt.svg`, `web/static/flags/tv.svg`, `web/static/flags/tz.svg`, `web/static/flags/va.svg`, `web/static/flags/vc.svg`, `web/static/flags/vg.svg`, `web/static/flags/vu.svg`, `web/static/flags/wf.svg`, `web/static/flags/yt.svg`, `.github/upstream-revision`]
- **具体变更**：同步 jp1337/easywall v2.29.4 的依赖、安全修复、资源和版本记录，保存上游提交。检查更新改用 znlnet/easywall，忽略上游旧缓存。脚本校验包版本，允许旧版 2.30.0 和 2.30.1 迁移到官方版本序列。

### 2026-12-13 08:31:38
- **修改原因**：同步候选提交需要单独触发完整检查，并避免向上游专属环境部署。
- **涉及文件**：[, , , , ]
- **具体变更**：允许手动或通过工作流调度构建、测试和安全检查，仅在上游仓库执行上游站点和演示镜像的部署。

### 2026-12-13 08:31:57
- **修改原因**：补记上一条同步检查记录中未显示的工作流文件名。
- **涉及文件**：[`.github/workflows/build.yml`, `.github/workflows/test.yml`, `.github/workflows/security.yml`, `.github/workflows/docs.yml`, `.github/workflows/publish-edge.yml`]
- **具体变更**：为同步任务开放三项检查的调度入口，并限定上游专属部署的运行范围。

### 2026-12-13 08:37:05
- **修改原因**：每日同步官方正式版，检查通过后自动合入并发布，冲突时交由维护者处理。
- **涉及文件**：[`.github/workflows/sync-upstream.yml`, `scripts/sync-upstream.sh`, `.github/workflows/release.yml`]
- **具体变更**：按已记录的上游提交三方合并，保留本仓库的工作流和历史记录。冲突时提交草稿 PR。候选分支通过构建、测试和安全检查后快进 main，发布流程核对同一提交的检查结果与官方标签。

### 2026-12-13 08:38:23
- **修改原因**：同步检查可能与正在执行的正式发布重叠。
- **涉及文件**：[`scripts/sync-upstream.sh`]
- **具体变更**：重试尚未发布的版本前检查是否已有运行中的发布任务，避免重复构建。

### 2026-12-13 08:45:03
- **修改原因**：发布 v2.29.4 时，GitHub 拒绝了带旧提交目标的草稿创建请求。
- **涉及文件**：[`.github/workflows/release.yml`]
- **具体变更**：标签已存在时校验其提交并使用已验证标签创建草稿，仅在缺少标签的手动调度中指定提交。发布说明链接到对应上游版本。

### 2026-12-22 09:26:37
- **修改原因**：同步上游正式版 v2.31.0。
- **涉及文件**：[`.codespellrc`, `.github/upstream-revision`, `CHANGELOG.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `config/web.toml`, `debian/changelog`, `docs-tech/dependencies.md`, `docs-tech/invariants.md`, `docs-tech/protocol.md`, `docs-tech/threat-model.md`, `docs/_config.yml`, `docs/_diagrams/README.md`, `docs/_diagrams/apply-flow.drawio`, `docs/_diagrams/apply-flow.mmd`, `docs/_diagrams/architecture.drawio`, `docs/_diagrams/architecture.mmd`, `docs/_diagrams/config-precedence.drawio`, `docs/_diagrams/config-precedence.mmd`, `docs/_diagrams/docker-coexist.drawio`, `docs/_diagrams/docker-coexist.mmd`, `docs/_diagrams/feed-order.drawio`, `docs/_diagrams/feed-order.mmd`, `docs/_diagrams/forwarding-path.drawio`, `docs/_diagrams/forwarding-path.mmd`, `docs/_diagrams/health-states.drawio`, `docs/_diagrams/health-states.mmd`, `docs/_diagrams/install-choice.drawio`, `docs/_diagrams/install-choice.mmd`, `docs/_diagrams/rule-order.drawio`, `docs/_diagrams/rule-order.mmd`, `docs/_diagrams/rule-states.drawio`, `docs/_diagrams/rule-states.mmd`, `docs/_docs/architecture.md`, `docs/_docs/changelog.md`, `docs/_docs/configuration.md`, `docs/_docs/contributing.md`, `docs/_docs/environment.md`, `docs/_docs/features/blocked-traffic.md`, `docs/_docs/features/feeds.md`, `docs/_docs/features/two-factor.md`, `docs/_docs/installation/first-run.md`, `docs/_docs/security.md`, `docs/assets/diagrams/apply-flow-dark.svg`, `docs/assets/diagrams/apply-flow-light.svg`, `docs/assets/diagrams/architecture-dark.svg`, `docs/assets/diagrams/architecture-light.svg`, `docs/assets/diagrams/config-precedence-dark.svg`, `docs/assets/diagrams/config-precedence-light.svg`, `docs/assets/diagrams/docker-coexist-dark.svg`, `docs/assets/diagrams/docker-coexist-light.svg`, `docs/assets/diagrams/feed-order-dark.svg`, `docs/assets/diagrams/feed-order-light.svg`, `docs/assets/diagrams/forwarding-path-dark.svg`, `docs/assets/diagrams/forwarding-path-light.svg`, `docs/assets/diagrams/health-states-dark.svg`, `docs/assets/diagrams/health-states-light.svg`, `docs/assets/diagrams/install-choice-dark.svg`, `docs/assets/diagrams/install-choice-light.svg`, `docs/assets/diagrams/rule-order-dark.svg`, `docs/assets/diagrams/rule-order-light.svg`, `docs/assets/diagrams/rule-states-dark.svg`, `docs/assets/diagrams/rule-states-light.svg`, `docs/schemas/web.schema.json`, `go.mod`, `go.sum`, `internal/core/feeds_integration_test.go`, `internal/core/feeds_test.go`, `internal/core/feedstore.go`, `internal/core/nftables_feeds_integration_test.go`, `internal/shared/env.go`, `internal/shared/env_test.go`, `internal/shared/feeds.go`, `internal/shared/go_version_test.go`, `internal/shared/models.go`, `internal/shared/protocol.go`, `internal/shared/protocol_test.go`, `internal/shared/version.go`, `internal/web/config.go`, `internal/web/countrytable.go`, `internal/web/diagram_palette_test.go`, `internal/web/factors.go`, `internal/web/feed_parse.go`, `internal/web/feed_state.go`, `internal/web/feeds.go`, `internal/web/handler_2fa.go`, `internal/web/handler_firstrun.go`, `internal/web/handler_passkey.go`, `internal/web/handler_password.go`, `internal/web/middleware.go`, `internal/web/provenance_test.go`, `internal/web/require_second_factor_test.go`, `internal/web/server.go`, `locales/de.json`, `locales/en.json`, `locales/fr.json`, `package-lock.json`, `package.json`, `renovate.json`, `scripts/render-diagrams.mjs`, `web/static/flags/ca.svg`]
- **具体变更**：将 jp1337/easywall 的版本 v2.31.0（31b584508d44096829179b7938875a09d9ab4375）与本仓库定制合并，保留本仓库的工作流配置。

### 2026-12-28 06:52:52
- **修改原因**：同步上游正式版 v2.33.0。
- **涉及文件**：[`.github/upstream-revision`, `CHANGELOG.md`, `README.md`, `debian/changelog`, `docs-tech/carried-forward.md`, `docs-tech/ci-and-release.md`, `docs-tech/field-checks.md`, `docs-tech/invariants.md`, `docs-tech/threat-model.md`, `docs/_config.yml`, `docs/_docs/changelog.md`, `docs/_docs/dependencies.md`, `docs/_docs/emergency.md`, `docs/_docs/features/feeds.md`, `docs/_docs/features/notifications.md`, `docs/_docs/installation/first-run.md`, `docs/_docs/roadmap.md`, `docs/_docs/security.md`, `docs/assets/img/screens/firstrun-dark.png`, `docs/assets/img/screens/firstrun-light.png`, `internal/core/daemon.go`, `internal/core/daemon_custom_validate_test.go`, `internal/shared/docs_dependencies_test.go`, `internal/shared/systemd_units_test.go`, `internal/shared/validate.go`, `internal/shared/version.go`, `internal/web/acme.go`, `internal/web/acme_test.go`, `internal/web/config.go`, `internal/web/handler_2fa.go`, `internal/web/handler_firstrun.go`, `internal/web/handler_firstrun_test.go`, `internal/web/handler_login.go`, `internal/web/handler_passkey.go`, `internal/web/handler_password.go`, `internal/web/i18n.go`, `internal/web/login_surface_test.go`, `internal/web/reauth.go`, `internal/web/reauth_test.go`, `internal/web/server.go`, `internal/web/sessionrevoke.go`, `internal/web/sessionrevoke_restart_test.go`, `internal/web/statedir.go`, `internal/web/testhelpers_test.go`, `locales/de.json`, `locales/en.json`, `locales/fr.json`, `package-lock.json`, `package.json`, `systemd/easywall-core.service`, `systemd/easywall-web.service`, `web/src/app.css`, `web/static/flags/ae.svg`, `web/static/flags/ag.svg`, `web/static/flags/ai.svg`, `web/static/flags/am.svg`, `web/static/flags/ao.svg`, `web/static/flags/aq.svg`, `web/static/flags/as.svg`, `web/static/flags/at.svg`, `web/static/flags/au.svg`, `web/static/flags/aw.svg`, `web/static/flags/ax.svg`, `web/static/flags/az.svg`, `web/static/flags/ba.svg`, `web/static/flags/be.svg`, `web/static/flags/bf.svg`, `web/static/flags/bg.svg`, `web/static/flags/bh.svg`, `web/static/flags/bi.svg`, `web/static/flags/bj.svg`, `web/static/flags/bm.svg`, `web/static/flags/br.svg`, `web/static/flags/bs.svg`, `web/static/flags/bt.svg`, `web/static/flags/bw.svg`, `web/static/flags/ca.svg`, `web/static/flags/cd.svg`, `web/static/flags/cf.svg`, `web/static/flags/cg.svg`, `web/static/flags/ci.svg`, `web/static/flags/ck.svg`, `web/static/flags/cl.svg`, `web/static/flags/cm.svg`, `web/static/flags/cn.svg`, `web/static/flags/cr.svg`, `web/static/flags/cu.svg`, `web/static/flags/cv.svg`, `web/static/flags/cy.svg`, `web/static/flags/cz.svg`, `web/static/flags/de.svg`, `web/static/flags/dj.svg`, `web/static/flags/dm.svg`, `web/static/flags/dz.svg`, `web/static/flags/ec.svg`, `web/static/flags/ee.svg`, `web/static/flags/eg.svg`, `web/static/flags/er.svg`, `web/static/flags/es.svg`, `web/static/flags/et.svg`, `web/static/flags/fj.svg`, `web/static/flags/fk.svg`, `web/static/flags/fm.svg`, `web/static/flags/fo.svg`, `web/static/flags/fr.svg`, `web/static/flags/gd.svg`, `web/static/flags/ge.svg`, `web/static/flags/gg.svg`, `web/static/flags/gm.svg`, `web/static/flags/gn.svg`, `web/static/flags/gr.svg`, `web/static/flags/gu.svg`, `web/static/flags/gw.svg`, `web/static/flags/gy.svg`, `web/static/flags/hk.svg`, `web/static/flags/ht.svg`, `web/static/flags/hu.svg`, `web/static/flags/id.svg`, `web/static/flags/il.svg`, `web/static/flags/im.svg`, `web/static/flags/in.svg`, `web/static/flags/iq.svg`, `web/static/flags/ir.svg`, `web/static/flags/je.svg`, `web/static/flags/jm.svg`, `web/static/flags/jo.svg`, `web/static/flags/jp.svg`, `web/static/flags/ki.svg`, `web/static/flags/km.svg`, `web/static/flags/kn.svg`, `web/static/flags/kp.svg`, `web/static/flags/kw.svg`, `web/static/flags/ky.svg`, `web/static/flags/la.svg`, `web/static/flags/lb.svg`, `web/static/flags/li.svg`, `web/static/flags/lk.svg`, `web/static/flags/lr.svg`, `web/static/flags/lu.svg`, `web/static/flags/lv.svg`, `web/static/flags/ma.svg`, `web/static/flags/mc.svg`, `web/static/flags/md.svg`, `web/static/flags/mg.svg`, `web/static/flags/mh.svg`, `web/static/flags/mk.svg`, `web/static/flags/ml.svg`, `web/static/flags/mn.svg`, `web/static/flags/mr.svg`, `web/static/flags/ms.svg`, `web/static/flags/mt.svg`, `web/static/flags/mu.svg`, `web/static/flags/mw.svg`, `web/static/flags/mx.svg`, `web/static/flags/my.svg`, `web/static/flags/mz.svg`, `web/static/flags/na.svg`, `web/static/flags/nc.svg`, `web/static/flags/nf.svg`, `web/static/flags/nl.svg`, `web/static/flags/np.svg`, `web/static/flags/nz.svg`, `web/static/flags/om.svg`, `web/static/flags/pa.svg`, `web/static/flags/pg.svg`, `web/static/flags/ph.svg`, `web/static/flags/pk.svg`, `web/static/flags/pl.svg`, `web/static/flags/pr.svg`, `web/static/flags/pt.svg`, `web/static/flags/pw.svg`, `web/static/flags/py.svg`, `web/static/flags/ro.svg`, `web/static/flags/ru.svg`, `web/static/flags/sb.svg`, `web/static/flags/sd.svg`, `web/static/flags/se.svg`, `web/static/flags/sg.svg`, `web/static/flags/si.svg`, `web/static/flags/sk.svg`, `web/static/flags/sl.svg`, `web/static/flags/sm.svg`, `web/static/flags/sn.svg`, `web/static/flags/so.svg`, `web/static/flags/sr.svg`, `web/static/flags/st.svg`, `web/static/flags/sx.svg`, `web/static/flags/sz.svg`, `web/static/flags/tc.svg`, `web/static/flags/td.svg`, `web/static/flags/tg.svg`, `web/static/flags/th.svg`, `web/static/flags/tj.svg`, `web/static/flags/tk.svg`, `web/static/flags/tl.svg`, `web/static/flags/to.svg`, `web/static/flags/tr.svg`, `web/static/flags/tt.svg`, `web/static/flags/tv.svg`, `web/static/flags/tz.svg`, `web/static/flags/ua.svg`, `web/static/flags/ug.svg`, `web/static/flags/va.svg`, `web/static/flags/vc.svg`, `web/static/flags/ve.svg`, `web/static/flags/vi.svg`, `web/static/flags/vn.svg`, `web/static/flags/ws.svg`, `web/static/flags/za.svg`, `web/static/flags/zm.svg`, `web/static/flags/zw.svg`, `web/static/style.css`, `web/templates/firstrun.html`]
- **具体变更**：将 jp1337/easywall 的版本 v2.33.0（3509e0bf134c879e175fac3e91cf6c94e1cd0a96）与本仓库定制合并，保留本仓库的工作流配置。

### 2026-12-28 16:53:00
- **修改原因**：提供 Debian 安装包的安全卸载入口，并记录使用方式。
- **涉及文件**：[`uninstall.sh`, `scripts/test-uninstall.sh`, `README.md`, `.github/workflows/test.yml`]
- **具体变更**：默认保留配置和数据，仅清理 Easywall 专属 nftables 表；支持预检查、彻底清除和显式非交互确认。增加模拟卸载回归测试并接入 CI。

### 2026-12-28 17:42:00
- **修改原因**：防止 Debian 卸载后的配置残留被误认为仍安装的 Easywall 实例。
- **涉及文件**：[`uninstall.sh`, `scripts/test-uninstall.sh`, `README.md`]
- **具体变更**：配置残留状态下仅允许处理无同名服务和规则表的包记录；不自动停止服务或删除规则表。记录迁移及人工核对注意事项，增加五项回归用例。

### 2026-12-28 17:44:00
- **修改原因**：解决上游同步与本仓库卸载改动的合并冲突。
- **涉及文件**：[`README.md`, `locales/zh.json`, `context.md`]
- **具体变更**：保留当前 main 的 README、卸载脚本及回归测试；补齐和校正四条简体中文翻译。

### 2026-12-28 18:01:00
- **修改原因**：拼写检查误将同步记录中的法罗群岛旗帜文件名识别为英文拼写错误。
- **涉及文件**：[`.codespellrc`]
- **具体变更**：仅豁免完整文件路径匹配，保留普通英文错拼检查。
