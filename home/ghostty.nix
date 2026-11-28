{ ... }:
{
  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 14;
      background-opacity = 0.9;
      term = "xterm-256color";
      title = "🌐 Local";
    };
  };

  home.sessionVariables.TERMINAL = "ghostty";
}
