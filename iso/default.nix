# Installer ISO: the NixOS minimal installer + this repo + the `install-workstation` command.
#   nix build .#iso        ->  result/iso/*.iso      (write it to a USB stick with dd or balenaEtcher)
{
  self,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  install-workstation = pkgs.writeShellApplication {
    name = "install-workstation";
    runtimeInputs = with pkgs; [
      parted
      cryptsetup
      dosfstools
      e2fsprogs
      util-linux
      git
      coreutils
      nixos-install-tools
    ];
    text = builtins.readFile ./install-workstation.sh;
  };
in
{
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  # the repo as it was when the ISO was built (tracked files only)
  environment.etc."nix-config".source = self;

  environment.systemPackages = [
    install-workstation
    pkgs.git
    pkgs.neovim
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # wifi from the console: `nmtui`
  networking.networkmanager.enable = true;
  networking.wireless.enable = lib.mkForce false;

  isoImage.isoName = "nixos-workstation-installer.iso";
  console.keyMap = "us";
  services.getty.helpLine = "Connect to the network with `nmtui`, then run: install-workstation /dev/nvme0n1";
}
