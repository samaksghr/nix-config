# Whatever host.yaml cannot say: a plain NixOS module.
{ config, pkgs, ... }:
{
  # --- disk encryption: the build fails if the root disk is not LUKS.
  # nixos-generate-config writes boot.initrd.luks.devices when the disk was opened with cryptsetup at install.
  # Testing in a VM without encryption? Comment this block out.
  assertions = [
    {
      assertion = config.boot.initrd.luks.devices != { };
      message = "hosts/workstation: root disk is not encrypted. Format it with `cryptsetup luksFormat`, open it, then regenerate hardware-configuration.nix (see README, NixOS section).";
    }
  ];

  # --- Intel graphics (UHD, Raptor Lake): video decoding in browsers and players
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

  # --- names that were in /etc/hosts on Ubuntu
  networking.hosts = {
    "10.0.30.5" = [ "git.dajaaj.fr" ];
    "240.126.4.240" = [ "noventis.shadow" ];
    "240.126.4.125" = [ "cumulus.shadow" ];
    "240.126.4.193" = [ "git.simplekey.shadow" ];
  };

  # More examples:
  #   services.tailscale.enable = true;
  #   environment.systemPackages = [ pkgs.solaar ];
}
