{
  description = "NixOS configuration for Corvus";

  inputs = {
    common.url = "github:alexeytroshkin/nixos-configurations/main?dir=modules";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Keep the project's own nixpkgs pin to match its Cachix kernel builds.
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    {
      nixosConfigurations.corvus = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
        ];
      };
    };
}
