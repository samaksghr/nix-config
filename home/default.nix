{ user, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./ssh.nix
    ./bitwarden.nix
    ./dotfiles.nix
    ./alacritty.nix
    ./gef.nix
    ./desktop/i3
  ];

  home = {
    inherit (user) username homeDirectory;
    stateVersion = "25.11"; # don't bump this later, it's not a version pin
  };

  # Non-NixOS integration: XDG_DATA_DIRS for .desktop files (apps show up in GNOME),
  # locale/terminfo fixes, and GPU drivers for Nix apps (one-time sudo step, see bootstrap.sh).
  targets.genericLinux.enable = true;
  xdg.enable = true;
  fonts.fontconfig.enable = true;

  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";

  # Optional i3 desktop (old setup). Ubuntu 26.04 GNOME is Wayland-only; you'd need `apt install i3`.
  my.i3.enable = false;
}
