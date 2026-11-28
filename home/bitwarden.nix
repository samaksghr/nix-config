{ pkgs, lib, ... }:
# Bitwarden desktop as the SSH agent.
# One-time, in the app: Settings → "Enable SSH agent", plus "Start to tray" / "Close to tray".
# The socket is created by the desktop app at ~/.bitwarden-ssh-agent.sock.
let
  sock = "$HOME/.bitwarden-ssh-agent.sock";
  bitwarden = pkgs.bitwarden-desktop;
in
{
  home.packages = [
    bitwarden
    pkgs.bitwarden-cli
  ];

  # Terminals
  home.sessionVariables.SSH_AUTH_SOCK = sock;
  programs.bash.initExtra = lib.mkAfter ''
    export SSH_AUTH_SOCK="${sock}"
  '';

  # GUI apps launched from GNOME (VS Code, CLion git…) read the systemd user env
  systemd.user.sessionVariables.SSH_AUTH_SOCK = "%h/.bitwarden-ssh-agent.sock";

  # ssh itself always talks to Bitwarden, even if SSH_AUTH_SOCK got overwritten
  programs.ssh.settings."*".IdentityAgent = "~/.bitwarden-ssh-agent.sock";

  # Start Bitwarden on login so the agent is there
  xdg.configFile."autostart/bitwarden.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Bitwarden
    Exec=${lib.getExe bitwarden}
    Icon=bitwarden
    X-GNOME-Autostart-enabled=true
  '';
}
