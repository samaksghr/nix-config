{ ... }:
# Uses upstream OpenSSH directive names (programs.ssh.settings replaced matchBlocks).
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "vps" = {
        HostName = "10.0.0.2";
        User = "dajaaj";
        Port = 45510;
        IdentityFile = "~/.ssh/vps.pub";
      };

      "git.dajaaj.fr" = {
        HostName = "git.dajaaj.fr";
        User = "dajaaj";
        Port = 29755;
        IdentityFile = "~/.ssh/personal.pub";
      };

      # Defaults for every host. Always rendered last by Home Manager.
      # IdentityAgent (Bitwarden) is added in bitwarden.nix.
      "*" = {
        ForwardAgent = false;
        HashKnownHosts = true;
        IdentitiesOnly = true;
      };
    };
  };
}
