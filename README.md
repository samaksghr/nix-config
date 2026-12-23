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

## NixOS

1. Boot the installer, partition and mount, then `nixos-generate-config --root /mnt` and copy the generated
   `hardware-configuration.nix` to `hosts/workstation/` (`git add` it: flakes only see tracked files).
2. In `user.nix` set `genericLinux = false` (adds the Hyprland desktop config to Home Manager).
3. `nixos-install --flake .#workstation`, reboot, log in as root on a console, `passwd dajaaj`.
4. Log in with greetd, clone the repo to `~/.config/home-manager`, then `hms`.

Hyprland keys: `SUPER+Enter` terminal, `SUPER+D` launcher, `SUPER+Q` close, `SUPER+1..9` workspaces, `SUPER+L` lock.

## Notes

- `nvim`, `tmux`, `alacritty` and `bash` configs live in `~/private/dotfiles` (cloned on the first switch, linked out of store).
  This repo only says where it is.
- Only public keys are stored here (`~/.ssh/<name>.pub`), private keys stay in Bitwarden.
- The repo holds public data only (IPs, public keys): keep that in mind if it is public.
- `fleet` keeps its own stable nixpkgs (26.05); apps follow unstable. Update the lib with `nix flake update fleet`.
