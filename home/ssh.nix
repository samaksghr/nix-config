{ user, ... }:
# Host entries come from user.nix. Uses upstream OpenSSH directive names.
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = user.sshHosts // {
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
