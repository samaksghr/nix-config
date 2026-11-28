{ lib, pkgs, config, ... }:
# Old i3 desktop from the NixOS days, kept intact but off by default (my.i3.enable).
# i3 itself must come from apt (`sudo apt install i3 feh picom i3lock-color`) so it
# shows up as a session in the login screen; Nix only handles its config here.
{
  options.my.i3.enable = lib.mkEnableOption "i3 desktop config (rofi, picom, i3status, i3lock)";

  imports = [
    ./i3.nix
    ./rofi.nix
    ./picom.nix
    ./i3status.nix
    ./i3lock.nix
  ];

  config = lib.mkIf config.my.i3.enable {
    home.packages = with pkgs; [ xdotool brightnessctl playerctl ];
  };
}
