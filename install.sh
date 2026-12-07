#!/usr/bin/env bash
set -euo pipefail

repo="znlnet/easywall"
ref="main"

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

command -v apt-get >/dev/null && command -v dpkg >/dev/null ||
    fail "This installer requires Debian or Ubuntu."
[[ -d /run/systemd/system ]] || fail "This installer requires a running systemd host."
command -v curl >/dev/null || fail "Install curl, then run this installer again."

arch=$(dpkg --print-architecture)
case "$arch" in
    amd64|arm64) ;;
    *) fail "Unsupported architecture: $arch. Use amd64 or arm64." ;;
esac

as_root=()
if (( EUID != 0 )); then
    command -v sudo >/dev/null || fail "Install sudo or run this installer as root."
    as_root=(sudo)
fi

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
download() {
    curl --fail --silent --show-error --location --retry 3 \
        --proto '=https' --proto-redir '=https' --output "$2" "$1"
}

printf 'Downloading %s (%s)…\n' "$repo" "$ref"
download "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" "$work_dir/source.tar.gz"
source_dir="$work_dir/source"
mkdir "$source_dir"
tar -xzf "$work_dir/source.tar.gz" -C "$source_dir" --strip-components=1

go_version=$(awk '$1 == "toolchain" {print $2; exit}' "$source_dir/go.mod")
[[ $go_version =~ ^go1\.[0-9]+\.[0-9]+$ ]] || fail "Could not read the pinned Go toolchain."
go_archive="$go_version.linux-$arch.tar.gz"
printf 'Downloading and verifying %s…\n' "$go_archive"
download "https://dl.google.com/go/$go_archive.sha256" "$work_dir/go.sha256"
checksum=$(<"$work_dir/go.sha256")
[[ $checksum =~ ^[0-9a-f]{64}$ ]] || fail "The Go download returned an invalid checksum."
download "https://dl.google.com/go/$go_archive" "$work_dir/$go_archive"
(cd "$work_dir" && printf '%s  %s\n' "$checksum" "$go_archive" | sha256sum --check --status) ||
    fail "The Go download did not match its published checksum."
tar -xzf "$work_dir/$go_archive" -C "$work_dir"

"${as_root[@]}" apt-get update
"${as_root[@]}" apt-get install -y --no-install-recommends build-essential debhelper
(
    cd "$source_dir"
    export PATH="$work_dir/go/bin:$PATH" GOTOOLCHAIN=local DEB_BUILD_OPTIONS=nocheck
    # Match the release workflow's package build using the downloaded Go toolchain.
    dpkg-buildpackage -us -uc -b -d
)

packages=("$work_dir"/easywall_*_"$arch".deb)
[[ ${#packages[@]} -eq 1 && -f ${packages[0]} ]] || fail "The expected Easywall package was not built."
chmod 0755 "$work_dir"
"${as_root[@]}" apt-get install -y --reinstall "${packages[0]}"
printf 'Easywall installed from %s. Open https://<server-ip>:12227 to finish setup.\n' "$repo"
