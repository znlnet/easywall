#!/usr/bin/env bash
set -euo pipefail

repo="znlnet/easywall"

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
        --proto '=https' --proto-redir '=https' "$@"
}

release_base="https://github.com/$repo/releases"
latest_url=$(download --output /dev/null --write-out '%{url_effective}' "$release_base/latest") ||
    fail "Could not find a published release for $repo."
tag="${latest_url#"$release_base/tag/"}"
[[ $tag != "$latest_url" && $tag =~ ^[A-Za-z0-9._+-]+$ ]] ||
    fail "Could not read the latest release tag for $repo."

asset="easywall_$arch.deb"
asset_base="$release_base/download/$tag"
printf 'Downloading %s %s (%s)…\n' "$repo" "$tag" "$arch"
download --output "$work_dir/SHA256SUMS" "$asset_base/SHA256SUMS" ||
    fail "Release $tag has no downloadable checksum file."
download --output "$work_dir/$asset" "$asset_base/$asset" ||
    fail "Release $tag has no downloadable $arch package."

checksum=$(awk -v file="$asset" '$2 == file { print $1 }' "$work_dir/SHA256SUMS")
[[ $checksum =~ ^[0-9a-f]{64}$ ]] || fail "Release $tag has no valid checksum for $asset."
(cd "$work_dir" && printf '%s  %s\n' "$checksum" "$asset" | sha256sum --check --status) ||
    fail "The package did not match its published checksum."
version=$(dpkg-deb --field "$work_dir/$asset" Version)
[[ "$tag" == "v$version" ]] || fail "Package version does not match $tag."
[[ $(dpkg-deb --field "$work_dir/$asset" Package) == easywall &&
   $(dpkg-deb --field "$work_dir/$asset" Architecture) == "$arch" ]] ||
    fail "The downloaded package does not match this system."

# The first two fork releases used numbers ahead of upstream. Permit only
# that transition, and only for a verified package on the official 2.29 line.
options=()
installed=$(dpkg-query -W -f='${Version}' easywall 2>/dev/null || true)
if [[ $installed == 2.30.0 || $installed == 2.30.1 ]] &&
    [[ $version =~ ^2\.29\.[0-9]+$ ]] && dpkg --compare-versions "$version" ge 2.29.4; then
    options+=(--allow-downgrades)
    printf 'Switching from fork version %s to upstream numbering (%s).\n' "$installed" "$version"
fi

"${as_root[@]}" apt-get update
chmod 0755 "$work_dir"
"${as_root[@]}" apt-get install -y --reinstall "${options[@]}" "$work_dir/$asset"
printf 'Easywall installed from %s. Open https://<server-ip>:12227 to finish setup.\n' "$repo"
