# nix-config

My apps, shell, git/ssh and dotfiles with Nix, on Ubuntu or on NixOS. The NixOS machine is built by my library
[nixos-fleet](https://git.dajaaj.fr/dajaaj/nixos-fleet).

```
flake.nix         entry point
user.nix          everything personal: username, git identities, ssh keys and hosts, dotfiles repo
overlays.nix      small nixpkgs fixes
home/             Home Manager (apps and dotfiles): one file per topic
  packages.nix      the apps: add or remove a line
  shell.nix  git.nix  ssh.nix  bitwarden.nix  dotfiles.nix
  hyprland.nix      the desktop, only on NixOS
hosts/workstation/  the NixOS machine (host.yaml, extra.nix, hardware-configuration.nix)
iso/              installer USB stick: this repo + `install-workstation` (encrypted install in one command)
ubuntu/           AppArmor profile so Nix apps start on Ubuntu
```

## Change something

| I want to… | Edit |
|---|---|
| add / remove an app | `home/packages.nix` |
| change email, git name, ssh host, key | `user.nix` |
| change aliases, functions, prompt | `bash/bashrc` in the dotfiles repo (live) |
| change nvim, tmux, alacritty | the dotfiles repo (live) |
| change the desktop (keys, bar, colors) | `home/hyprland.nix` |
| change the system (NixOS) | `hosts/workstation/host.yaml`, or `extra.nix` for anything else |

Apply with `hms` (apps) and `nrs` (NixOS system). `hmu` updates `flake.lock` first, `hme` opens the repo, `hmgc` cleans old generations.

## Ubuntu

```sh
sh <(curl -L https://nixos.org/nix/install) --daemon            # then open a new shell
git clone https://git.dajaaj.fr/dajaaj/nix-config.git ~/.config/home-manager && cd ~/.config/home-manager
nix --extra-experimental-features 'nix-command flakes' run .#home-manager -- switch -b hm-backup --flake .#dajaaj

# once: lets Nix-built Electron apps (Discord, VS Code, Obsidian…) start on Ubuntu >= 24.04
sudo install -m 644 ubuntu/nix-store-userns.apparmor /etc/apparmor.d/nix-store-userns
sudo apparmor_parser -r /etc/apparmor.d/nix-store-userns
```

Log out and in. Open Bitwarden → Settings → *Enable SSH agent*, then `ssh-add -L`.
Docker, Wireshark and other root-level things come from apt.

## Installer ISO (NixOS)

```sh
nix build .#iso                       # needs the repo committed or `git add`ed; result/iso/*.iso
sudo dd if=result/iso/*.iso of=/dev/sdX bs=4M status=progress conv=fsync    # sdX = the USB stick
```

Boot the stick (UEFI), connect with `nmtui` if you are on wifi, then `install-workstation /dev/nvme0n1`.
It erases the disk after a `YES`, asks for the LUKS passphrase, installs from the copy of this repo inside the ISO, and asks
for the password of `dajaaj`. The ISO has the repo as it was when you built it: rebuild it after changing the config.
The install still downloads packages (the ISO does not contain them); the manual steps below do the same by hand.

## NixOS

The root disk is encrypted (LUKS): the build fails if it is not (see `hosts/workstation/extra.nix`).

1. Boot the installer, then partition (UEFI). On the laptop the disk is `/dev/nvme0n1` (partitions `p1`, `p2`), in a VM `/dev/vda`:
   ```sh
   parted /dev/vda -- mklabel gpt
   parted /dev/vda -- mkpart ESP fat32 1MiB 1GiB
   parted /dev/vda -- set 1 esp on
   parted /dev/vda -- mkpart root 1GiB 100%
   mkfs.fat -F32 -n BOOT /dev/vda1
   cryptsetup luksFormat --type luks2 /dev/vda2      # choose a strong passphrase
   cryptsetup open /dev/vda2 cryptroot
   mkfs.ext4 -L nixos /dev/mapper/cryptroot
   mount /dev/mapper/cryptroot /mnt && mkdir -p /mnt/boot && mount -o umask=0077 /dev/vda1 /mnt/boot
   ```
2. Get the repo and generate the hardware file while the disk is open (it records the LUKS device):
   ```sh
   export NIX_CONFIG="experimental-features = nix-command flakes"
   nix-shell -p git --run "git clone https://git.dajaaj.fr/dajaaj/nix-config.git /mnt/etc/nixos-config"
   cd /mnt/etc/nixos-config
   nixos-generate-config --root /mnt --show-hardware-config > hosts/workstation/hardware-configuration.nix
   git add hosts/workstation/hardware-configuration.nix      # flakes only see tracked files
   ```
3. `nixos-install --flake .#workstation --no-root-passwd`, then `nixos-enter --root /mnt -c 'passwd dajaaj'`, reboot.
   At boot you type the LUKS passphrase, then log in with greetd.
4. In `user.nix` set `genericLinux = false` (adds the Hyprland desktop config), clone the repo to `~/.config/home-manager`, then `hms`.

Hyprland keys: `SUPER+Enter` terminal, `SUPER+D` launcher, `SUPER+Q` close, `SUPER+1..9` workspaces, `SUPER+L` lock.

## Notes

- `nvim`, `tmux`, `alacritty` and `bash` configs live in `~/private/dotfiles` (cloned on the first switch, linked out of store).
  This repo only says where it is.
- Only public keys are stored here (`~/.ssh/<name>.pub`), private keys stay in Bitwarden.
- The repo holds public data only (IPs, public keys): keep that in mind if it is public.
- `fleet` keeps its own stable nixpkgs (26.05); apps follow unstable. Update the lib with `nix flake update fleet`.
