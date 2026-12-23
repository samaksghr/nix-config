{ user, ... }:
# Only what Nix has to know about. Your own aliases, functions and prompt go in
# ~/private/dotfiles/bash/bashrc (sourced from dotfiles.nix), edited live, no switch.
let
  flake = "${user.configDir}#${user.username}";
in
{
  home.sessionPath = [ "$HOME/.local/bin" ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  programs.bash = {
    enable = true;
    historyControl = [
      "ignoredups"
      "erasedups"
    ];
    historySize = 50000;

    # these depend on where the repo is, so they stay here
    shellAliases = {
      hms = "home-manager switch --flake ${flake}";
      hmu = "nix flake update --flake ${user.configDir} && home-manager switch --flake ${flake}";
      hme = "$EDITOR ${user.configDir}";
      hmgc = "home-manager expire-generations '-14 days' && nix-collect-garbage";
      # NixOS only
      nrs = "sudo nixos-rebuild switch --flake ${user.configDir}#workstation";
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
