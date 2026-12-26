{
  description = "nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # `nixpkgs` above is the base for everything not in a group below. Fast-moving tools come
    # from one input per group (packages.nix names the groups), so
    # `nix flake update nixpkgs-<group>` moves only that group.
    nixpkgs-toolchains.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-clis.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-containers.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-terminal.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    inputs@{ self, nix-darwin, ... }:
    let
      system = "aarch64-darwin";
      userConfig = import ./user-config.nix;
      # Where this checkout lives: feeds the Neovim link, which the zshrc alias follows.
      repoPath = "${userConfig.home}/nix-darwin";
      # One package set per fast-moving group, each from its own input.
      fastPkgs =
        input:
        import input {
          inherit system;
          config.allowUnfree = true;
        };
      fast = {
        toolchains = fastPkgs inputs.nixpkgs-toolchains;
        clis = fastPkgs inputs.nixpkgs-clis;
        containers = fastPkgs inputs.nixpkgs-containers;
        terminal = fastPkgs inputs.nixpkgs-terminal;
      };
    in
    {
      # x86_64-linux is the GitHub runner (.github/workflows/check.yml).
      formatter = inputs.nixpkgs.lib.genAttrs [ system "x86_64-linux" ] (
        s: inputs.nixpkgs.legacyPackages.${s}.nixfmt-tree
      );

      # `nix flake check` does not look inside darwinConfigurations by itself.
      checks.${system}.system = self.darwinConfigurations.${userConfig.hostname}.system;

      darwinConfigurations.${userConfig.hostname} = nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit
            inputs
            self
            userConfig
            system
            repoPath
            fast
            ;
          packagesFile = ./packages.nix;
        };
        modules = [
          ./darwin
        ];
      };
    };
}
