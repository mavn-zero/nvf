{
  description = "Mavn's nvf configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nvf,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    lib = nixpkgs.lib;

    config = nvf.lib.neovimConfiguration {
      inherit pkgs;
      modules = [
        {
          config.vim = lib.mkMerge [
            (import ./options.nix {inherit pkgs;})
            (import ./keymaps.nix)
            (import ./lsp.nix {inherit lib pkgs;})
            (import ./ui.nix)
            (import ./plugins.nix)
          ];
        }
      ];
    };
  in {
    packages.${system}.default = config.neovim;
  };
}
