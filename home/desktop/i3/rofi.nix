{ config, lib, pkgs, ... }:
let
  spotlightDark = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/newmanls/rofi-themes-collection/refs/heads/master/themes/windows11-grid-dark.rasi";
    sha256 = "192j59hyinw1qwxhm5rkrb6h4n7dahr98k5x622pglv4pqj9dw6p";
  };
in
{
  config = lib.mkIf config.my.i3.enable {

  home.activation.installRofiTheme = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.local/share/rofi/themes"
    if [ ! -f "$HOME/.local/share/rofi/themes/spotlight-dark.rasi" ]; then
      cp ${spotlightDark} "$HOME/.local/share/rofi/themes/spotlight-dark.rasi"
    fi
  '';

  programs.rofi = {
    enable = true;
    theme = "spotlight-dark";
    settings = {
      modi = "drun,run,window";
      show-icons = true;
      icon-theme = "Papirus";
    };
  };

};
}
