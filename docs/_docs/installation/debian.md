---
layout: default
title: Debian / Ubuntu
description: The .deb package — two systemd units, config in /etc/easywall, done.
---

# Debian / Ubuntu

```bash
curl -fsSL https://raw.githubusercontent.com/znlnet/easywall/main/install.sh -o easywall-install.sh && bash easywall-install.sh
```

The installer supports Debian and Ubuntu hosts running systemd on `amd64` or
`arm64`. It downloads the prebuilt Debian package from the latest release of
`znlnet/easywall`, checks its SHA-256 checksum, and installs it with APT. Run
the same command to update.

Then open `https://<server>:12227` and complete the
[setup]({{ '/docs/installation/first-run/' | relative_url }}). The setup token it
asks for is in `sudo journalctl -u easywall-web -g 'setup token'` — the install
prints that command too. The certificate is
self-signed on first start, so the browser will warn — accept it, or
[configure your own](#your-own-certificate).

## Where everything lives

| Path | |
|---|---|
| `/etc/easywall/easywall.toml` | core: firewall options, acceptance window, Docker |
| `/etc/easywall/web.toml` | web: auth, TLS, language, bind address |
| `/var/lib/easywall/rules.json` | the three rule sets |
| `/var/lib/easywall/web/` | web: passkeys, the TOTP replay guard, the version cache |
| `/var/log/easywall/audit.log` | [audit log]({{ '/docs/features/audit-log/' | relative_url }}), rotated daily |
| `/etc/easywall/*.toml.template` | the commented defaults the package carries |

Full key reference: [Configuration]({{ '/docs/configuration/' | relative_url }}).

**Upgrades never touch your two `.toml` files.** The package installs the
templates and creates each real file only when it is missing. So neither is a
dpkg conffile, and an upgrade cannot prompt about one or overwrite it. easywall
edits both itself. The settings pages write `easywall.toml`. The wizard and the
password page write `web.toml`. A file a program rewrites has no business
being managed by the package manager. The templates are also where to look for a
key a newer release added: they are replaced on upgrade, your files are not.

To start over from a default, delete the file and reinstall the package, or copy
the template yourself:

```bash
sudo cp /etc/easywall/easywall.toml.template /etc/easywall/easywall.toml
sudo chown root:root /etc/easywall/easywall.toml && sudo chmod 600 /etc/easywall/easywall.toml
sudo systemctl restart easywall-core
```

## Running it

```bash
systemctl status  easywall-core easywall-web
journalctl -u easywall-core -f
journalctl -u easywall-web  -f
systemctl restart easywall-core easywall-web
```

`easywall-core` runs as root; `easywall-web` runs as the unprivileged `easywall`
user. Both start on boot, and the core now puts the last confirmed rules back
into the kernel when it does — see
[Recovery & Panic Mode]({{ '/docs/features/recovery/' | relative_url }}).

## Your own certificate

```toml
# /etc/easywall/web.toml
[tls]
cert = "/etc/letsencrypt/live/example.com/fullchain.pem"
key  = "/etc/letsencrypt/live/example.com/privkey.pem"
```

```bash
systemctl restart easywall-web
```

The `easywall` user must be able to read both files — a Let's Encrypt `privkey.pem`
is `root:root 0600` by default.

## Removing it

```bash
sudo apt remove easywall          # keeps /etc/easywall, the rules and the audit log
sudo apt purge  easywall          # removes /etc/easywall, /var/lib/easywall, /var/log/easywall
```

The `easywall` system user and group stay after a purge.

Purging does **not** flush the rules from the kernel. Do that first if you want the
host open again:

```bash
sudo nft delete table inet easywall
```
