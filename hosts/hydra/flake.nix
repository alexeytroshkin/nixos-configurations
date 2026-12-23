{
  description = "NixOS configuration for Hydra";

  inputs = {
    common.url = "github:alexeytroshkin/nixos-configurations/main?dir=modules";
    dank-greeter.inputs.nixpkgs.follows = "nixpkgs";
    dank-greeter.url = "github:duxlabs-dev/dux-greeter";
    dms.inputs.nixpkgs.follows = "nixpkgs";
    dms.url = "github:duxlabs-dev/dux-shell/stable";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    niri.inputs.nixpkgs.follows = "nixpkgs";
    niri.url = "github:epireyn/niri-flake";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    {
      nixosConfigurations.hydra = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          inputs.home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.p47hf1nd3r = import ./home.nix;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
        ];
      };
    };
}
