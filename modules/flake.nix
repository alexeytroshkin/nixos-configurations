{
  description = "Shared NixOS and Home Manager modules";

  outputs =
    { self }:
    {
      nixosModules = {
        niri = import ./nixos/desktop/niri.nix;
        podman = import ./nixos/virtualisation/podman.nix;
        sops = import ./nixos/sops;
      };

      homeModules = {
        niri = import ./home/desktop/niri.nix;
        niri-keybinds = import ./home/desktop/niri-keybinds.nix;
        obsidian = import ./home/obsidian;
        obsidian-expansion = import ./home/obsidian/vaults/expansion.nix;
        shell = import ./home/shell.nix;
        terminal = import ./home/terminal.nix;
        vscode = import ./home/vscode;
        xdg = import ./home/xdg;
      };

      lib.larksuitePackages = pkgs: {
        larksuite = pkgs.callPackage ./home/larksuite { };
        larksuite-cli = pkgs.callPackage ./home/larksuite-cli { };
      };
    };
}
