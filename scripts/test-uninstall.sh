#!/usr/bin/env bash
# Run the destructive branches with mocked commands only. No host services,
# package database or firewall are changed. Run: bash scripts/test-uninstall.sh
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
script="$root/uninstall.sh"
bash -n "$script"
bash "$script" --help >/dev/null
if bash "$script" --invalid >/dev/null 2>&1; then
    echo 'invalid option unexpectedly accepted' >&2; exit 1
fi
# The package's purge checks real path names. Never exercise those checks on
# a host that actually has Easywall installed.
for p in /etc/easywall /var/lib/easywall /var/log/easywall /run/easywall; do
    [[ ! -e "$p" && ! -L "$p" ]] || { echo "Use a clean test host: $p" >&2; exit 1; }
done
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
export MOCK_DIR="$work" SCRIPT="$script"
cat > "$work/driver" <<'DRIVER'
#!/usr/bin/env bash
set -euo pipefail
source "$SCRIPT"
# State persists in files because command substitutions run in subshells.
dpkg-query() {
    [[ "$SCENARIO" != query-error ]] || return 1
    printf 'other\tinstalled\n'
    local state
    state=$(cat "$MOCK_DIR/state")
    [[ "$state" == absent ]] || printf 'easywall\t%s\n' "$state"
}
dpkg() {
    printf 'dpkg %s\n' "$*" >> "$MOCK_DIR/log"
    if [[ "$1" == --no-act ]]; then
        [[ "$SCENARIO" != preflight-error ]]; return
    fi
    case "$*" in
        '--remove easywall')
            [[ "$SCENARIO" != remove-error ]] || return 1
            printf 'config-files\n' > "$MOCK_DIR/state" ;;
        '--purge easywall')
            [[ "$SCENARIO" != purge-error ]] || return 1
            printf 'absent\n' > "$MOCK_DIR/state" ;;
        *) return 99 ;;
    esac
}
systemctl() {
    case "$1" in
        show)
            case "$2" in
                --property=LoadState)
                    [[ "$SCENARIO" != load-error ]] || return 1
                    if [[ $(cat "$MOCK_DIR/state") == config-files && "$SCENARIO" =~ ^(repeat|purge-retained|residue-table|residue-table-purge|residue-table-dry-run|late-table)$ ]]; then
                        printf 'not-found\n'; return 1
                    fi
                    printf 'loaded\n' ;;
                --property=ActiveState)
                    if [[ "$SCENARIO" == active-error || ! -f "$MOCK_DIR/$4.stopped" ]]; then
                        printf 'active\n'
                    else printf 'inactive\n'; fi ;;
                --property=MainPID)
                    if [[ "$SCENARIO" == pid-error ]]; then printf '123\n'; else printf '0\n'; fi ;;
                *) return 99 ;;
            esac ;;
        stop)
            printf 'stop %s\n' "$2" >> "$MOCK_DIR/log"
            [[ "$SCENARIO" != stop-error ]] || return 1
            touch "$MOCK_DIR/$2.stopped" ;;
        *) return 99 ;;
    esac
}
nft() {
    case "$*" in
        'list tables')
            [[ "$SCENARIO" != nft-read-error ]] || return 1
            printf 'table inet unrelated\n'
            if [[ "$SCENARIO" == late-table ]]; then
                if [[ -e "$MOCK_DIR/listed" ]]; then
                    printf 'present\n' > "$MOCK_DIR/table"
                else
                    touch "$MOCK_DIR/listed"
                fi
            fi
            if [[ $(cat "$MOCK_DIR/table") == present ]]; then printf 'table inet easywall\n'; fi ;;
        'delete table inet easywall')
            printf 'nft %s\n' "$*" >> "$MOCK_DIR/log"
            [[ "$SCENARIO" != nft-delete-error ]] || return 1
            if [[ "$SCENARIO" != still-present ]]; then printf 'absent\n' > "$MOCK_DIR/table"; fi ;;
        *) printf 'unexpected nft %s\n' "$*" >> "$MOCK_DIR/log"; return 99 ;;
    esac
}
uninstall "$@"
DRIVER

count=0
run_case() {
    local scenario=$1 state=$2 table=$3 purge=$4 yes=$5 dry=$6 expected_rc=$7 expected_state=$8 expected_table=$9 expected_ops=${10}
    rm -f "$work/"*.stopped "$work/listed"
    printf '%s\n' "$state" > "$work/state"
    printf '%s\n' "$table" > "$work/table"
    : > "$work/log"
    local rc=0 actual
    SCENARIO="$scenario" bash "$work/driver" "$purge" "$yes" "$dry" </dev/null > "$work/output" 2>&1 || rc=$?
    actual=$(grep -Ev '^dpkg --no-act ' "$work/log" || :)
    if [[ "$rc" != "$expected_rc" ||
          $(cat "$work/state") != "$expected_state" ||
          $(cat "$work/table") != "$expected_table" ||
          "$actual" != "$expected_ops" ]]; then
        printf 'FAIL %s (exit %s)\n' "$scenario" "$rc" >&2
        cat "$work/output" "$work/log" >&2
        exit 1
    fi
    printf 'PASS %s\n' "$scenario"
    count=$((count + 1))
}

stops=$'stop easywall-web.service\nstop easywall-core.service\nstop easywall-selftest.service'
remove=$'dpkg --remove easywall'
delete=$'nft delete table inet easywall'
purge=$'dpkg --purge easywall'
run_case default installed present 0 1 0 0 config-files absent "$stops"$'\n'"$remove"$'\n'"$delete"
run_case purge installed present 1 1 0 0 absent absent "$stops"$'\n'"$remove"$'\n'"$delete"$'\n'"$purge"
run_case dry-run installed present 1 1 1 0 installed present ''
run_case no-confirmation installed present 0 0 0 1 installed present ''
run_case repeat config-files absent 0 1 0 0 config-files absent ''
run_case purge-retained config-files absent 1 1 0 0 absent absent "$purge"
run_case residue-table config-files present 0 1 0 1 config-files present ''
run_case residue-table-purge config-files present 1 1 0 1 config-files present ''
run_case residue-table-dry-run config-files present 1 1 1 1 config-files present ''
run_case residue-loaded-unit config-files absent 1 1 0 1 config-files absent ''
run_case late-table config-files absent 1 1 0 1 config-files present ''
run_case absent absent absent 0 1 0 0 absent absent ''
run_case unowned-table absent present 0 1 0 1 absent present ''
run_case query-error installed present 0 1 0 1 installed present ''
run_case nft-read-error installed present 0 1 0 1 installed present ''
run_case preflight-error installed present 0 1 0 1 installed present ''
run_case load-error installed present 0 1 0 1 installed present ''
run_case stop-error installed present 0 1 0 1 installed present 'stop easywall-web.service'
run_case active-error installed present 0 1 0 1 installed present "$stops"
run_case pid-error installed present 0 1 0 1 installed present "$stops"
run_case remove-error installed present 0 1 0 1 installed present "$stops"$'\n'"$remove"
run_case nft-delete-error installed present 1 1 0 1 config-files present "$stops"$'\n'"$remove"$'\n'"$delete"
run_case still-present installed present 1 1 0 1 config-files present "$stops"$'\n'"$remove"$'\n'"$delete"
run_case purge-error installed present 1 1 0 1 config-files absent "$stops"$'\n'"$remove"$'\n'"$delete"$'\n'"$purge"
printf '%s mocked uninstall cases passed.\n' "$count"
