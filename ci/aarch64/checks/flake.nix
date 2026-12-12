{
  description = "ojuny-desktop checks CI target";

  inputs.target.url = "path:../../..";
  inputs.nixpkgs.follows = "target/nixpkgs";

  outputs =
    { target, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;

      systems = [
        "aarch64-linux"
      ];

      testSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      testModules = [
        ../../../tests/binds-check.nix
        ../../../tests/inventory-checks.nix
        ../../../tests/light-nix-defaults.nix
        ../../../tests/light-nix-flake.nix
        ../../../tests/light-nix-home.nix
        ../../../tests/light-nix-lib.nix
        ../../../tests/light-nix-nixos.nix
        ../../../tests/light-nix-options.nix
        ../../../tests/menu-check.nix
        ../../../tests/session-check.nix
        ../../../tests/snap-check.nix
        ../../../tests/wallpaper-check.nix
      ];

      parentChecks = target.checks or { };

      checksFor =
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          moduleChecks = lib.foldl' (
            acc: module:
            acc
            // (import module {
              target = targetWithChecks;
              inherit pkgs lib system;
            }).checks
          ) { } testModules;
          defaultCheck = pkgs.runCommand "check-default" { } ''
            echo ${moduleChecks.menu-extra-entries} >/dev/null
            echo ${moduleChecks.wallpaper-set} >/dev/null
            touch $out
          '';
        in
        moduleChecks
        // {
          default = defaultCheck;
        };

      targetWithChecks = target // {
        checks =
          parentChecks // lib.genAttrs testSystems (system: (parentChecks.${system} or { }) // checksFor system);
      };

      mkFull =
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          checks = checksFor system;
        in
        pkgs.linkFarm "ojuny-desktop-checks-full-${system}" (
          lib.mapAttrsToList (name: check: {
            inherit name;
            path = check;
          }) checks
        );
    in
    {
      hydraJobs = builtins.listToAttrs (
        map (system: {
          name = system;
          value = {
            full = mkFull system;
          };
        }) systems
      );
    };
}
