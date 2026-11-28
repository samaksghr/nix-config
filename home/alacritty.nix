{
  config,
  pkgs,
  user,
  ...
}:
# Alacritty from Nix; its config lives in the dotfiles repo (alacritty/alacritty.toml),
# linked out of store so edits apply live (Alacritty reloads it automatically).
{
  home.packages = [ pkgs.alacritty ];

  xdg.configFile."alacritty".source =
    config.lib.file.mkOutOfStoreSymlink "${user.dotfiles.dir}/alacritty";

  home.sessionVariables.TERMINAL = "alacritty";
}
