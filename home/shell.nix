{ lib, user, ... }:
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

    shellAliases = {
      ll = "ls -lah";
      v = "nvim";

      gs = "git status";
      gp = "git pull";

      dcup = "docker compose up";

      # Home Manager
      hms = "home-manager switch --flake ${flake}";
      hmu = "nix flake update --flake ${user.configDir} && home-manager switch --flake ${flake}";
      hme = "$EDITOR ${user.configDir}";
      hmgc = "home-manager expire-generations '-14 days' && nix-collect-garbage";
    };

    initExtra = ''
      # git add + commit + push in one go:  gcp "message"
      gcp() { git add -A && git commit -m "$1" && git push; }

      # personal python venv, only if it exists
      [ -f "$HOME/.venv/bin/activate" ] && source "$HOME/.venv/bin/activate"
    '';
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
