#!/usr/bin/env bash
# Fresh Ubuntu -> fully configured workstation.
#
#   wget -qO- https://git.dajaaj.fr/dajaaj/nix-config/raw/branch/main/bootstrap.sh | bash
#   (or: git clone ... ~/.config/home-manager && ~/.config/home-manager/bootstrap.sh)
#
# Safe to re-run: every step checks whether it's already done.
# Flags: --no-apt  --no-apparmor  --no-sudo-path
set -euo pipefail

CONFIG_REPO="${CONFIG_REPO:-https://git.dajaaj.fr/dajaaj/nix-config.git}"
CONFIG_PUSH="${CONFIG_PUSH:-git.dajaaj.fr:dajaaj/nix-config.git}"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/home-manager}"

DO_APT=1 DO_APPARMOR=1 DO_SUDO_PATH=1
for arg in "$@"; do
  case "$arg" in
    --no-apt) DO_APT=0 ;;
    --no-apparmor) DO_APPARMOR=0 ;;
    --no-sudo-path) DO_SUDO_PATH=0 ;;
    *) echo "unknown flag: $arg" >&2; exit 1 ;;
  esac
done

step() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }

[ "$(id -u)" -ne 0 ] || { echo "Run as your normal user, not root (sudo is used when needed)." >&2; exit 1; }
grep -qi ubuntu /etc/os-release || warn "Not Ubuntu — continuing anyway."
sudo -v

# ---------------------------------------------------------------------------
step "Base packages (curl, git, xz)"
sudo apt-get update -qq
sudo apt-get install -y -qq curl git xz-utils ca-certificates >/dev/null

# ---------------------------------------------------------------------------
step "Nix (multi-user, flakes enabled)"
if ! command -v nix >/dev/null 2>&1 && [ ! -e /nix/var/nix/profiles/default/bin/nix ]; then
  extra_conf="$(mktemp)"
  printf 'experimental-features = nix-command flakes\ntrusted-users = root %s\n' "$USER" >"$extra_conf"
  curl --proto '=https' --tlsv1.2 -fsSL https://nixos.org/nix/install \
    | sh -s -- --daemon --yes --nix-extra-conf-file "$extra_conf"
  rm -f "$extra_conf"
else
  echo "already installed"
  if ! grep -qs 'flakes' /etc/nix/nix.conf; then
    echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf >/dev/null
    sudo systemctl restart nix-daemon
  fi
fi
# shellcheck disable=SC1091
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# ---------------------------------------------------------------------------
step "Config repo -> $CONFIG_DIR"
# If this script runs from a checkout (e.g. ~/private/nix-config), use that checkout and
# point ~/.config/home-manager at it. If it was piped from wget/curl, clone instead.
script_dir=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
  [ -f "$script_dir/flake.nix" ] && [ -f "$script_dir/user.nix" ] || script_dir=""
fi

backup_existing() {
  local bak
  bak="$CONFIG_DIR.bak-$(date +%Y%m%d-%H%M%S)"
  echo "moving existing $CONFIG_DIR to $bak"
  mv "$CONFIG_DIR" "$bak"
}

mkdir -p "$(dirname "$CONFIG_DIR")"
if [ -n "$script_dir" ] && [ "$script_dir" != "$(readlink -f "$CONFIG_DIR" 2>/dev/null || true)" ]; then
  # running from a checkout that isn't CONFIG_DIR yet -> symlink
  if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then backup_existing; fi
  ln -s "$script_dir" "$CONFIG_DIR"
  echo "linked $CONFIG_DIR -> $script_dir"
elif [ -d "$CONFIG_DIR/.git" ] && [ -f "$CONFIG_DIR/flake.nix" ]; then
  echo "already in place ($(readlink -f "$CONFIG_DIR"))"
else
  if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then backup_existing; fi
  git clone "$CONFIG_REPO" "$CONFIG_DIR"
  git -C "$CONFIG_DIR" remote set-url --push origin "$CONFIG_PUSH"
fi

# ---------------------------------------------------------------------------
step "Home Manager switch (first run takes a while)"
# Existing ~/.bashrc, ~/.profile… are moved to *.hm-backup instead of failing.
log="$(mktemp)"
flake_dir="$(readlink -f "$CONFIG_DIR")"
nix run "$flake_dir#home-manager" -- switch -b hm-backup --flake "$flake_dir#$USER" 2>&1 | tee "$log"

# ---------------------------------------------------------------------------
step "GPU drivers for Nix apps (/run/opengl-driver)"
gpu_setup="$(grep -o '/nix/store/[^ ]*-non-nixos-gpu/bin/non-nixos-gpu-setup' "$log" | tail -n1 || true)"
if [ -n "$gpu_setup" ]; then
  sudo "$gpu_setup"
else
  echo "up to date"
fi
rm -f "$log"

# ---------------------------------------------------------------------------
if [ "$DO_APPARMOR" = 1 ] && [ -d /etc/apparmor.d ]; then
  step "AppArmor: allow user namespaces for /nix/store (Electron/Chromium sandbox)"
  # Ubuntu ≥ 24.04 blocks unprivileged userns, which breaks the sandbox of Nix-built
  # Electron apps (Discord, VS Code, Obsidian, Bitwarden…). This grants userns to
  # binaries in /nix/store only, instead of disabling the restriction system-wide.
  sudo tee /etc/apparmor.d/nix-store-userns >/dev/null <<'EOF'
abi <abi/4.0>,
include <tunables/global>

profile nix-store-userns /nix/store/** flags=(unconfined) {
  userns,
  include if exists <local/nix-store-userns>
}
EOF
  sudo apparmor_parser -r /etc/apparmor.d/nix-store-userns
fi

# ---------------------------------------------------------------------------
if [ "$DO_SUDO_PATH" = 1 ]; then
  step "sudo: keep Nix tools on PATH (sudo tcpdump, sudo nmap, sudo openvpn…)"
  tmp="$(mktemp)"
  cat >"$tmp" <<EOF
Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin:$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin"
EOF
  sudo visudo -cf "$tmp" >/dev/null && sudo install -m 0440 "$tmp" /etc/sudoers.d/90-nix-path
  rm -f "$tmp"
fi

# ---------------------------------------------------------------------------
if [ "$DO_APT" = 1 ]; then
  step "System packages (system/apt-packages.txt)"
  mapfile -t pkgs < <(grep -Ev '^\s*(#|$)' "$CONFIG_DIR/system/apt-packages.txt")
  if [ "${#pkgs[@]}" -gt 0 ]; then
    echo "wireshark-common wireshark-common/install-setuid boolean true" | sudo debconf-set-selections
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}" >/dev/null
  fi
  for g in docker wireshark; do
    getent group "$g" >/dev/null && sudo usermod -aG "$g" "$USER"
  done
fi

# ---------------------------------------------------------------------------
step "Done"
cat <<EOF

Remaining manual steps:
  1. Log out and back in (PATH, fonts, groups, autostart).
  2. Open Bitwarden, log in, then Settings:
       - Enable SSH agent
       - Start to tray / Close to tray
  3. Check:   ssh-add -L          # your keys from the vault
              ssh -T git.dajaaj.fr
  4. Day to day:  hme (edit config)  ·  hms (apply)  ·  hmu (update + apply)
EOF
