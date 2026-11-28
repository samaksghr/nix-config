# nix-config

Home Manager (standalone, flakes) for **Ubuntu 26.04**. Installs every user app, plus
shell, git identities, SSH through the **Bitwarden agent**, and nvim/tmux from the
[dotfiles](https://git.dajaaj.fr/dajaaj/dotfiles) repo.

## New machine

```sh
wget -qO- https://git.dajaaj.fr/dajaaj/nix-config/raw/branch/main/bootstrap.sh | bash
```

Then log out and back in, open Bitwarden → Settings → **Enable SSH agent**
(and *Start to tray*), and check `ssh-add -L`.

`bootstrap.sh` is idempotent. Re-run it anytime. It:

1. installs curl/git, then **Nix** (multi-user, flakes on)
2. clones this repo to `~/.config/home-manager`
3. runs `home-manager switch` with the HM version pinned in `flake.lock`
   (existing `~/.bashrc`, `~/.profile`… are moved to `*.hm-backup`)
4. sets up GPU drivers for Nix apps (`targets.genericLinux`, one sudo step)
5. adds an AppArmor profile so Nix-built Electron apps (Discord, VS Code, Obsidian,
   Bitwarden…) can use their sandbox on Ubuntu ≥ 24.04 (`--no-apparmor` to skip)
6. adds the Nix profile to sudo's `secure_path` so `sudo tcpdump` / `sudo nmap` work
   (`--no-sudo-path` to skip)
7. installs the few apt packages in `system/apt-packages.txt` (`--no-apt` to skip)

Both repos must be **public** (or reachable over HTTPS without auth). On a fresh machine
there's no SSH key until Bitwarden is running. They hold public keys only, never secrets.

## Layout

```
user.nix                 ← username, paths, repo URLs, git identities, public keys
flake.nix
home/
  packages.nix           ← all apps: add/remove here
  shell.nix              bash, aliases, fzf, direnv
  git.nix                identity per folder (~/personal, ~/school, ~/private)
  ssh.nix                hosts (vps, git.dajaaj.fr)
  bitwarden.nix          Bitwarden desktop + agent socket + autostart
  dotfiles.nix           clones ~/dotfiles, links ~/.config/nvim and tmux.conf
  ghostty.nix  gef.nix
  desktop/i3/            old i3 setup, off (my.i3.enable)
system/apt-packages.txt  daemons / udev / setcap only (docker, wireshark, solaar)
bootstrap.sh
```

## Daily use

| alias  | does |
|--------|------|
| `hme`  | open this repo in nvim |
| `hms`  | `home-manager switch` |
| `hmu`  | update `flake.lock` + switch |
| `hmgc` | drop generations older than 14 days + garbage collect |

Commit `flake.lock` after `hmu`. It's what makes a new machine identical to this one.

## How SSH / git identities work

- Private keys live only in Bitwarden. `~/.ssh/*.pub` are public keys written by HM.
- `~/.ssh/config` has `IdentityAgent ~/.bitwarden-ssh-agent.sock` on `Host *`, so ssh
  uses Bitwarden even if GNOME's keyring exported its own `SSH_AUTH_SOCK`.
- Any repo under `~/personal/`, `~/school/` or `~/private/` gets that folder's
  name/email, and `core.sshCommand` forces the matching key
  (this replaces the old direnv `.envrc` files + 1Password socket).

## Not handled by Nix

- **i3**: needs a login session, so install with apt (`i3 feh picom i3lock`) and set
  `my.i3.enable = true`. Ubuntu 26.04's GNOME session is Wayland-only.
- **VMware Workstation**: Broadcom `.bundle` (kernel modules).
- **CLion**: currently marked insecure in nixpkgs (see comment in `packages.nix`).
