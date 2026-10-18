{
  description = "One flake to rule them all";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://cache.nixos-cuda.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  inputs = {
    dank-greeter.inputs.nixpkgs.follows = "nixpkgs";
    dank-greeter.url = "github:AvengeMedia/dank-greeter";
    dms.inputs.nixpkgs.follows = "nixpkgs";
    dms.url = "github:AvengeMedia/DankMaterialShell/stable";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    llm-agents.url = "github:numtide/llm-agents.nix";
    niri.inputs.nixpkgs.follows = "nixpkgs";
    niri.url = "github:epireyn/niri-flake";
    nix-alien.url = "github:thiagokokada/nix-alien";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    zen-browser.inputs.home-manager.follows = "home-manager";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
  };

  outputs =
    inputs@{
      self,
      home-manager,
      nixpkgs,
      nixos-hardware,
      sops-nix,
      ...
    }:
    {
      overlays.unityhub = import ./overlays/unityhub.nix;

      nixosConfigurations = {
        hydra = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/hydra/configuration.nix
            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [ self.overlays.unityhub ];
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.p47hf1nd3r = import ./hosts/hydra/home.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
        };
        andromeda = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/andromeda/configuration.nix
            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [ self.overlays.unityhub ];
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.p47hf1nd3r = import ./hosts/andromeda/home.nix;
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
        };
        corvus = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/corvus/configuration.nix ];
        };
      };
    };

}
