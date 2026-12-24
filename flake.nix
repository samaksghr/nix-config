{
  description = "dajaaj — apps and dotfiles with Home Manager (Ubuntu or NixOS), NixOS workstation via nixos-fleet";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # My NixOS library: hosts/<name>/host.yaml -> a NixOS machine. Needs the `workstation` platform (v0.2.0).
    # It keeps its own nixpkgs (stable 26.05): the system is stable, the apps (nixpkgs above) are unstable.
    # Do not make it follow `nixpkgs`: the library does not build on unstable yet (journald.extraConfig was removed).
    fleet.url = "git+https://git.dajaaj.fr/dajaaj/nixos-fleet?ref=refs/tags/v0.2.0";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      fleet,
      ...
    }:
    let
      system = "x86_64-linux";
      user = import ./user.nix;

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = import ./overlays.nix;
      };
    in
    {
      # Apps, shell, git, ssh, dotfiles. Works on Ubuntu (any distro with Nix) and on NixOS:
      #   home-manager switch --flake .#dajaaj
      homeConfigurations.${user.username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit user; };
        modules = [ ./home ];
      };

      # The system: one folder in hosts/ per NixOS machine.
      #   sudo nixos-rebuild switch --flake .#workstation
      nixosConfigurations =
        fleet.lib.mkFleet {
          hostsDir = ./hosts;
          extraModules = [ { nixpkgs.config.allowUnfree = true; } ];
        }
        // {
          # Installer USB stick (see iso/). Uses the library's nixpkgs, like the hosts.
          installer = fleet.inputs.nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = { inherit self; };
            modules = [ ./iso ];
          };
        };

      # `nix run .#home-manager -- switch --flake .` uses the exact HM version pinned in flake.lock
      packages.${system} = {
        home-manager = home-manager.packages.${system}.home-manager;
        iso = self.nixosConfigurations.installer.config.system.build.isoImage; # nix build .#iso
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
