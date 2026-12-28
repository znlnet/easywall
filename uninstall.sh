#!/usr/bin/env bash
# Uninstall the Easywall Debian package (znlnet/easywall).
set -euo pipefail
export LC_ALL=C

fail() { printf '错误：%s\n' "$*" >&2; exit 1; }
usage() {
    cat <<'HELP'
Easywall Debian / Ubuntu 卸载脚本

用法：
  sudo bash easywall-uninstall.sh [--purge] [--yes] [--dry-run]
  默认          卸载程序、服务和 Easywall 自己的 nftables 表，保留配置和数据。
  --purge       同时通过 dpkg 清除 Easywall 配置、数据、日志（不可恢复）。
  --yes         跳过交互确认（仍执行检查）。
  --dry-run     只检查并显示计划，不停止服务、不改防火墙、不卸载。
  -h, --help    显示帮助。

仅用于通过官方/中文版 .deb 安装的 Easywall，不适用于 Docker 或旧 Python 版。
请先确认其他防火墙已接管，建议通过服务器控制台运行。
HELP
}

# Query the whole package status database (only print Easywall's status).
package_status() {
    dpkg-query -W -f='${Package}\t${db:Status-Status}\n' |
        awk -F '\t' '$1 == "easywall" { print $2 }'
}

table_present() {
    grep -Eq '^[[:space:]]*table[[:space:]]+inet[[:space:]]+easywall[[:space:]]*$' <<< "$1"
}

units=(easywall-web.service easywall-core.service easywall-selftest.service)

# Not-found is normal on a repeat uninstall; other status errors are not.
unit_load() {
    local state
    if ! state=$(systemctl show --property=LoadState --value "$1"); then
        [[ "$state" == not-found ]] || return 1
    fi
    [[ -n "$state" ]] || return 1
    printf '%s\n' "$state"
}

verify_stopped() {
    local unit load active pid
    for unit in "${units[@]}"; do
        load=$(unit_load "$unit") || fail "无法查询 $unit。未删除防火墙规则。"
        [[ "$load" != not-found ]] || continue
        active=$(systemctl show --property=ActiveState --value "$unit") ||
            fail "无法确认 $unit 状态。未删除防火墙规则。"
        pid=$(systemctl show --property=MainPID --value "$unit") ||
            fail "无法确认 $unit 进程。未删除防火墙规则。"
        [[ "$active" == inactive || "$active" == failed ]] && [[ "$pid" == 0 ]] ||
            fail "$unit 尚未完全停止。未删除防火墙规则。"
    done
}

# A dpkg residue cannot establish ownership of a current service or table.
# Never stop services or delete nftables rules based only on config-files.
verify_residue_only() {
    local tables=$1 unit load
    ! table_present "$tables" ||
        fail '仅检测到 Debian 包的配置残留，但仍有同名防火墙表。可能归属于 Docker/手工安装；请确认归属后手动处理，本脚本不会删除它。'
    for unit in "${units[@]}"; do
        load=$(unit_load "$unit") || fail "无法查询 $unit。未作修改。"
        [[ "$load" == not-found ]] ||
            fail "仅检测到 Debian 包的配置残留，但 $unit 仍存在。请确认服务归属，本脚本不会停止它。"
    done
}

uninstall() {
    local purge=$1 yes=$2 dry=$3 state tables unit load answer
    state=$(package_status) || fail "无法读取 dpkg 数据库。"
    tables=$(nft list tables) || fail "无法读取 nftables 表，停止卸载，未作修改。"

    case "$state" in
        ''|not-installed)
            if table_present "$tables"; then
                fail '未检测到 Easywall Debian 包，但仍有同名防火墙表。可能是 Docker/手工安装，请先确认归属；本脚本不会删除它。'
            fi
            if (( purge )); then
                for unit in /etc/easywall /var/lib/easywall /var/log/easywall /run/easywall; do
                    [[ ! -e "$unit" && ! -L "$unit" ]] ||
                        fail "未检测到 Debian 包，但仍有路径残留：$unit；请确认归属后手动处理。"
                done
            fi
            printf '未检测到 Easywall Debian 包或规则表，无需卸载。\n'
            return
            ;;
        installed) ;;
        config-files) verify_residue_only "$tables" ;;
        *) fail "Easywall 的 dpkg 状态异常：$state。请先修复包管理器。" ;;
    esac

    printf 'Easywall 包状态：%s\n' "$state"
    if [[ "$state" == installed ]]; then
        printf '计划：停止 Easywall 专属服务；卸载 Easywall 包；仅清理 table inet easywall。\n'
    else
        printf '计划：仅处理 Debian 包的配置残留；不会停止服务或删除防火墙规则。\n'
    fi
    if (( purge )); then
        printf '清除模式：配置、证书、认证信息、规则数据及日志将被删除。请事先备份。\n'
    else
        printf '保留模式：配置、认证数据、已保存规则及日志保留以便重新安装。\n'
    fi
    printf '警告：卸载后不再有 Easywall 防火墙保护；请先确认备用防火墙及独立控制台可用。\n'

    # Fail early if reverse dependencies or package state prevent removal.
    if [[ "$state" == installed ]]; then
        dpkg --no-act --remove easywall || fail 'dpkg 移除预检查失败。'
    fi
    if (( purge )); then
        dpkg --no-act --purge easywall || fail 'dpkg 清除预检查失败。'
    fi
    if (( dry )); then printf '预检查完成，未修改系统。\n'; return; fi
    if (( ! yes )); then
        [[ -t 0 ]] || fail '非交互运行需明确指定 --yes；未修改系统。'
        read -r -p '输入 UNINSTALL 确认卸载：' answer || fail '确认取消。'
        [[ "$answer" == UNINSTALL ]] || { printf '已取消。\n'; return; }
    fi

    if [[ "$state" == installed ]]; then
        # Stop the web first, then the privileged core, then self-test.
        for unit in "${units[@]}"; do
            load=$(unit_load "$unit") || fail "无法查询 $unit。"
            [[ "$load" == not-found ]] || systemctl stop "$unit" || fail "停止 $unit 失败。"
        done
        verify_stopped
        # Keep config-files in dpkg until the rule-table cleanup has succeeded.
        dpkg --remove easywall || fail '卸载包失败；没有删除防火墙规则，请检查服务状态。'
        verify_stopped
        tables=$(nft list tables) || fail '包已卸载，但无法读取规则表；请先确认规则归属后手动处理。'
        if table_present "$tables"; then
            nft delete table inet easywall || fail '包已卸载，但规则表清理失败；配置保留，请确认规则归属后手动处理。'
        fi
    else
        # Recheck after confirmation. A later install may have created a new
        # service or table; a residual package is never proof of ownership.
        tables=$(nft list tables) || fail '无法读取规则表，未作修改。'
        verify_residue_only "$tables"
    fi
    tables=$(nft list tables) || fail '无法核实规则表是否已清理。'
    ! table_present "$tables" || fail 'Easywall 规则表仍存在；请确认归属后手动处理。'
    if (( purge )); then
        dpkg --purge easywall || fail '清除配置失败，程序及规则已处理，请检查后重试。'
    fi
    state=$(package_status) || fail '无法核实卸载结果。'
    case "$state" in
        ''|not-installed) ;;
        config-files) (( ! purge )) || fail '仍有 dpkg 配置残留。' ;;
        *) fail "卸载未完成，包状态：$state" ;;
    esac
    if (( purge )); then
        for unit in /etc/easywall /var/lib/easywall /var/log/easywall /run/easywall; do
            [[ ! -e "$unit" && ! -L "$unit" ]] ||
                fail "包已卸载，但仍有路径残留：$unit；请确认归属后手动处理。"
        done
    fi
    printf 'Easywall 已卸载，专属 nftables 表已清除。未全局清空规则或卸载依赖。\n'
    if (( ! purge )); then printf '保留原有配置和数据；需要彻底删除时再运行 --purge。\n'; fi
}

main() {
    local purge=0 yes=0 dry=0 cmd
    while (( $# )); do
        case "$1" in
            --purge) purge=1 ;;
            --yes) yes=1 ;;
            --dry-run) dry=1 ;;
            -h|--help) usage; return ;;
            *) fail "未知参数：$1（使用 --help 查看帮助）" ;;
        esac
        shift
    done
    (( EUID == 0 )) || fail '请使用 sudo bash easywall-uninstall.sh 运行。'
    [[ -d /run/systemd/system ]] || fail '需要 Debian/Ubuntu 上运行中的 systemd，不支持容器。'
    for cmd in dpkg dpkg-query systemctl nft awk grep; do
        command -v "$cmd" >/dev/null || fail "缺少命令：$cmd"
    done
    uninstall "$purge" "$yes" "$dry"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
