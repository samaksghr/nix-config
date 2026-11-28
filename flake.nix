{
  description = "dajaaj — Home Manager config for Ubuntu (apps, shell, git/ssh, dotfiles)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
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
      homeConfigurations.${user.username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit user; };
        modules = [ ./home ];
      };

      # `nix run .#home-manager -- switch --flake .` uses the exact HM version pinned in flake.lock
      packages.${system}.home-manager = home-manager.packages.${system}.home-manager;

      formatter.${system} = pkgs.nixfmt;
    };
}
