{
  inputs = {
    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    };

    nixpkgs = {
      url = "nixpkgs/nixos-26.11";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
    };

    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    codex-desktop-linux = {
      url = "github:ilysenko/codex-desktop-linux";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    polaris-streamer = {
      url = "github:darbster145/polaris-streamer-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Upstream Polaris, used only for its package; the module comes from polaris-streamer.
    polaris = {
      url = "git+https://github.com/papi-ux/polaris?ref=refs/tags/v1.5.0.1&submodules=1";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Optional: Homebrew taps for crapple
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };

    radar = {
      url = "github:skyhook-io/homebrew-tap";
      flake = false;
    };

  };

  outputs =
    {
      self,
      nixpkgs-unstable,
      nixpkgs,
      home-manager,
      nixos-hardware,
      disko,
      claude-desktop,
      codex-desktop-linux,
      nix-darwin,
      nix-homebrew,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
      ];
      # This is a function that generates an attribute by calling a function
      # passed to it, with each system as an argument
      forAllSystems = nixpkgs-unstable.lib.genAttrs systems;

      # TODO - Get single stable package generation working
      # stable-pkgs = forAllSystems (system: stable-nixpkgs.legacyPackages.${system});

    in
    {
      # Custom packages
      # Accessible through 'nix build', 'nix shell', etc
      # Only expose packages whose meta.platforms include this system.
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs-unstable.legacyPackages.${system};
        in
        nixpkgs-unstable.lib.filterAttrs (
          _: pkg: nixpkgs-unstable.lib.meta.availableOn pkgs.stdenv.hostPlatform pkg
        ) (import ./pkgs pkgs)
      );
      formatter = forAllSystems (system: nixpkgs-unstable.legacyPackages.${system}.nixfmt-tree);
      overlays = import ./overlays { inherit inputs; };
      nixosModules = import ./modules/nixos;
      homeManagerModules = import ./modules/home-manager;

      nixosConfigurations = {
        framenix = nixpkgs-unstable.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          system = "x86_64-linux";
          modules = [
            ./hosts/nixos/framenix/configuration.nix
            nixos-hardware.nixosModules.framework-intel-core-ultra-series3
          ];
        };

        brixos = nixpkgs-unstable.lib.nixosSystem {
          specialArgs = { inherit inputs outputs; };
          modules = [
            ./hosts/nixos/brixos/configuration.nix
            inputs.polaris-streamer.nixosModules.default
            ./hosts/nixos/brixos/polaris-stream.nix
          ];
        };

        onix = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          system = "aarch64-linux";
          modules = [
            ./hosts/nixos/onix/configuration.nix
            disko.nixosModules.disko
          ];
        };
      };

      darwinConfigurations = {
        brads-Apple-MacBook-Pro = nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs outputs; };
          system = "aarch64-darwin";
          modules = [
            ./hosts/darwin/brads-Apple-MacBook-Pro/configuration.nix
            nix-homebrew.darwinModules.nix-homebrew
          ];
        };

      };

      homeConfigurations = {
        "brad@framenix" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs-unstable.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home-manager/framenix.nix
          ];
        };

        "brad@brixos" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs-unstable.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home-manager/brixos.nix
          ];
        };

        "brad@brads-Apple-MacBook-Pro" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs-unstable.legacyPackages.aarch64-darwin;
          extraSpecialArgs = { inherit inputs outputs; };
          modules = [
            ./home-manager/brads-Apple-MacBook-Pro.nix
          ];
        };

      };
    };
}
