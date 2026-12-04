{
  description = "Ojuny Desktop - pre-configured mangoWM + Dux Modular Shell";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-shell = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-gop = {
      url = "github:duxlabs-dev/dux-gop";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-search = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-calendar = {
      url = "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-files = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ojuny-login-splash = {
      url = "github:ojuny-project/ojuny-login-splash";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      nixpkgs,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      inherit (lib.fileset) toList fileFilter;

      isNixModule = file: file.hasExt "nix" && file.name != "flake.nix" && !lib.hasPrefix "_" file.name;

      importTree = path: toList (fileFilter isNixModule path);
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = importTree ./modules ++ [
        ./tests/binds-check.nix
        ./tests/inventory-checks.nix
        ./tests/light-nix-defaults.nix
        ./tests/light-nix-flake.nix
        ./tests/light-nix-home.nix
        ./tests/light-nix-lib.nix
        ./tests/light-nix-options.nix
        ./tests/light-nix-nixos.nix
        ./tests/menu-check.nix
        ./tests/session-check.nix
        ./tests/snap-check.nix
        ./tests/wallpaper-check.nix
        inputs.flake-parts.flakeModules.modules
        inputs.home-manager.flakeModules.home-manager
      ];

      systems = [ "x86_64-linux" ];

      perSystem =
        { pkgs, system, ... }:
        {
          checks.default = pkgs.runCommand "check-default" { } ''
            echo ${self.checks.${system}.menu-extra-entries} >/dev/null
            echo ${self.checks.${system}.wallpaper-set} >/dev/null
            touch $out
          '';

          checks.hydra-jobs =
            assert builtins.attrNames self.hydraJobs == [ "x86_64-linux" ];
            assert self.hydraJobs.x86_64-linux ? full;
            pkgs.runCommand "check-hydra-jobs" { } ''
              touch $out
            '';

          apps.ci = {
            type = "app";
            program = "${
              pkgs.writeShellApplication {
                name = "ci";
                runtimeInputs = [ pkgs.nix ];
                text = ''
                  exec nix flake check "$@"
                '';
              }
            }/bin/ci";
          };
        };

      flake = {
        hydraJobs = {
          x86_64-linux =
            let
              lib = nixpkgs.lib;
              pkgs = nixpkgs.legacyPackages.x86_64-linux;
              packageOutputs = lib.filterAttrs (_: lib.isDerivation) (self.packages.x86_64-linux or { });
              systemOutputs = lib.filterAttrs (
                _: configuration: (configuration.pkgs.stdenv.hostPlatform.system or null) == "x86_64-linux"
              ) (self.nixosConfigurations or { });
              entries =
                lib.mapAttrsToList (name: package: {
                  name = "package-${name}";
                  path = package;
                }) packageOutputs
                ++ lib.mapAttrsToList (name: configuration: {
                  name = "system-${name}";
                  path = configuration.config.system.build.toplevel;
                }) systemOutputs;
            in
            packageOutputs
            // lib.mapAttrs' (
              name: configuration: lib.nameValuePair "system-${name}" configuration.config.system.build.toplevel
            ) systemOutputs
            // {
              full = pkgs.linkFarm "ojuny-desktop-full" entries;
              checks = self.checks.x86_64-linux;
            };
        };

        nixosModules.default = self.modules.nixos.ojuny-desktop;
        homeManagerModules.default = self.modules.homeManager.ojuny-desktop;
        homeModules.default = self.modules.homeManager.ojuny-desktop;
        wallpaperPresets = import ./lib/wallpaper-presets.nix;
        barPresets = import ./lib/defaults/bar-presets.nix;
      };
    };
}
