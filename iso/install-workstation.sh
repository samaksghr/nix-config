# shellcheck shell=bash
# Installs the NixOS workstation on a blank disk, encrypted with LUKS. ERASES THE DISK.
#   install-workstation /dev/nvme0n1
set -euo pipefail

disk="${1:-}"
host="workstation"
[ -b "$disk" ] || { echo "usage: install-workstation /dev/<disk>   (lsblk shows the disks)" >&2; exit 1; }
[ -d /sys/firmware/efi ] || { echo "This machine booted in BIOS mode: the config expects UEFI." >&2; exit 1; }

# /dev/nvme0n1 -> /dev/nvme0n1p1 ; /dev/vda -> /dev/vda1
part() { case "$1" in *[0-9]) echo "${1}p$2" ;; *) echo "${1}$2" ;; esac; }
esp="$(part "$disk" 1)"
root="$(part "$disk" 2)"

echo "About to ERASE everything on:"
lsblk -o NAME,SIZE,MODEL,FSTYPE "$disk"
read -r -p "Type YES (in capitals) to continue: " ok
[ "$ok" = "YES" ] || { echo "Aborted."; exit 1; }

echo "==> Partitions"
umount -R /mnt 2>/dev/null || true
cryptsetup close cryptroot 2>/dev/null || true
parted -s "$disk" -- mklabel gpt \
  mkpart ESP fat32 1MiB 1GiB set 1 esp on \
  mkpart root 1GiB 100%
udevadm settle
mkfs.fat -F32 -n BOOT "$esp"

echo "==> Encryption: choose the passphrase you will type at every boot"
cryptsetup luksFormat --type luks2 "$root"
cryptsetup open "$root" cryptroot
mkfs.ext4 -L nixos /dev/mapper/cryptroot

mount /dev/mapper/cryptroot /mnt
mkdir -p /mnt/boot
mount -o umask=0077 "$esp" /mnt/boot

echo "==> Config"
dest=/mnt/etc/nixos-config
mkdir -p "$dest"
# /etc/nix-config is a link to the read-only Nix store: copy the files (-L), writable (no-preserve=mode)
cp -rL --no-preserve=mode,ownership /etc/nix-config/. "$dest/"
git -C "$dest" init -q
nixos-generate-config --root /mnt --show-hardware-config >"$dest/hosts/$host/hardware-configuration.nix"
git -C "$dest" add -A

echo "==> Install (needs the network: nmtui to connect to wifi)"
nixos-install --flake "$dest#$host" --no-root-passwd

echo "==> Password for the user"
nixos-enter --root /mnt -c 'passwd dajaaj'

cat <<MSG

Done. Reboot (remove the USB stick): you type the disk passphrase, then log in.
The config is in /etc/nixos-config. After the first login:
  git clone <your repo> ~/.config/home-manager   (user.nix: genericLinux = false), then: hms
MSG
