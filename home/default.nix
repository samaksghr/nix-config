{ lib, user, ... }:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./ssh.nix
    ./bitwarden.nix
    ./dotfiles.nix
  ]
  # The desktop (Hyprland, waybar…) only on NixOS. On Ubuntu you keep GNOME.
  ++ lib.optional (!user.genericLinux) ./hyprland.nix;

  home = {
    inherit (user) username homeDirectory;
    stateVersion = "25.11"; # don't bump this later, it's not a version pin
  };

  # Non-NixOS integration: apps show up in GNOME, locale fixes, GPU drivers for Nix apps
  # (one-time sudo step: Home Manager prints the command).
  targets.genericLinux.enable = user.genericLinux;
  xdg.enable = true;
  fonts.fontconfig.enable = true;

  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";
}
