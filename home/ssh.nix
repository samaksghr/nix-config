{ ... }:
# Uses upstream OpenSSH directive names (programs.ssh.settings replaced matchBlocks).
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "vps" = {
        HostName = "151.80.133.75";
        User = "debian";
        Port = 45510;
        IdentityFile = "~/.ssh/vps.pub";
      };

      # homelab
      "hl-dockers" = {
        HostName = "10.0.30.2";
        User = "debian";
        Port = 31256;
        IdentityFile = "~/.ssh/dockers.pub";
      };

      "git.dajaaj.fr" = {
        HostName = "git.dajaaj.fr";
        User = "dajaaj";
        Port = 29755;
        IdentityFile = "~/.ssh/personal.pub";
      };
      
      "proxmox" = {
        HostName = "192.168.1.19";
        User = "root";
        Port = 22;
        IdentityFile = "~/.ssh/proxmox.pub";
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
