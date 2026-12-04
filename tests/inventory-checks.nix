{ self, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    let
      menuLib = import ../lib/dank-menu.nix { inherit lib; };
      menuFixture = {
        learn = {
          icon = "school";
          label = "Learn";
        };
        "learn.keybinds" = {
          icon = "keyboard";
          label = "Keybinds";
          action = "dms ipc call keybinds open binds";
        };
      };
      extraEntryFixture = {
        "learn.menu-fixture" = {
          icon = "science";
          label = "Menu fixture";
          action = "true";
        };
      };
      mergedMenu = menuLib.merge menuFixture extraEntryFixture;
      menuJson = menuLib.toMenuJson mergedMenu;

      wallpaperPresets = import ../lib/wallpaper-presets.nix;
      stylixColors = import ../lib/stylix-colors.nix { inherit lib; };
      wallpaperSet = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = wallpaperPresets;
        colors = stylixColors.everforestDarkHard;
        userDirectory = null;
      };
      emptyWallpaperSet = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = { };
        colors = stylixColors.everforestDarkHard;
        userDirectory = null;
      };

      snapEnv = {
        nativeBuildInputs = [
          pkgs.bash
          pkgs.coreutils
          pkgs.diffutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.jq
        ];
        SNAP_SCRIPT = ../lib/scripts/ojuny-snap.sh;
        SNAP_HARNESS = ../scripts/test-ojuny-snap.sh;
      };

      docsEnv = {
        nativeBuildInputs = [
          pkgs.bash
          pkgs.coreutils
          pkgs.git
          pkgs.gnugrep
          pkgs.gnused
          pkgs.python3
          pkgs.ripgrep
          pkgs.yq-go
        ];
        GEN_PY = ../scripts/gen-options.py;
        GEN_NIX = ../scripts/gen-options.nix;
        OPTIONS_MD = ../options.generated.md;
        DOCS_YML = ../.github/workflows/docs.yml;
      };
    in
    {
      # INVENTORY: flake.4.1
      checks.inventory-flake-4-1 =
        pkgs.runCommand "check-inventory-flake-4-1"
          {
            nativeBuildInputs = [ self.checks.${system}.default ];
          }
          ''
            test -e ${self.checks.${system}.menu-extra-entries}
            test -e ${self.checks.${system}.wallpaper-set}
            touch $out
          '';

      # INVENTORY: flake.4.2
      checks.inventory-flake-4-2 =
        assert lib.hasSuffix "-check-default" (
          builtins.baseNameOf (builtins.unsafeDiscardStringContext "${self.checks.${system}.default}")
        );
        pkgs.runCommand "check-inventory-flake-4-2" { } ''
          touch $out
        '';

      # INVENTORY: flake.5.1
      checks.inventory-flake-5-1 =
        assert mergedMenu.learn == menuFixture.learn;
        assert mergedMenu."learn.keybinds" == menuFixture."learn.keybinds";
        assert lib.removeAttrs mergedMenu [ "learn.menu-fixture" ] == menuFixture;
        pkgs.runCommand "check-inventory-flake-5-1" { } ''
          touch $out
        '';

      # INVENTORY: flake.5.2
      checks.inventory-flake-5-2 =
        assert lib.hasInfix "\"learn.menu-fixture\"" menuJson;
        assert lib.hasInfix "\"Menu fixture\"" menuJson;
        assert
          !(builtins.tryEval (
            assert lib.hasInfix "\"Menu fixture\"" (
              menuLib.toMenuJson (lib.recursiveUpdate mergedMenu { "learn.menu-fixture".label = null; })
            );
            true
          )).success;
        pkgs.runCommand "check-inventory-flake-5-2" { } ''
          touch $out
        '';

      # INVENTORY: flake.5.3
      checks.inventory-flake-5-3 =
        assert
          !(builtins.tryEval (
            assert lib.hasInfix "\"learn.keybinds\"" (
              menuLib.toMenuJson (builtins.removeAttrs mergedMenu [ "learn.keybinds" ])
            );
            true
          )).success;
        pkgs.runCommand "check-inventory-flake-5-3" { } ''
          touch $out
        '';

      # INVENTORY: flake.6.1
      checks.inventory-flake-6-1 = pkgs.runCommand "check-inventory-flake-6-1" { } ''
        test -f ${wallpaperSet.directory}/builtin/default.png
        test -f ${wallpaperSet.directory}/builtin/city.png
        test -e ${wallpaperSet.directory}/builtin
        touch $out
      '';

      # INVENTORY: flake.6.2
      checks.inventory-flake-6-2 = pkgs.runCommand "check-inventory-flake-6-2" { } ''
        set +e
        test -f ${emptyWallpaperSet.directory}/builtin/default.png
        missing_builtin=$?
        test -f ${emptyWallpaperSet.selected}
        missing_selected=$?
        set -e
        test "$missing_builtin" -ne 0
        test "$missing_selected" -ne 0
        touch $out
      '';

      checks.inventory-flake-7-1 = pkgs.runCommand "check-inventory-flake-7-1" snapEnv ''
        bash ${./snap-checks.sh} flake.7.1
        touch $out
      '';

      checks.inventory-snap-2-3 = pkgs.runCommand "check-inventory-snap-2-3" snapEnv ''
        bash ${./snap-checks.sh} snap.2.3
        touch $out
      '';

      checks.inventory-snap-4-1 = pkgs.runCommand "check-inventory-snap-4-1" snapEnv ''
        bash ${./snap-checks.sh} snap.4.1
        touch $out
      '';

      checks.inventory-snap-4-2 = pkgs.runCommand "check-inventory-snap-4-2" snapEnv ''
        bash ${./snap-checks.sh} snap.4.2
        touch $out
      '';

      checks.inventory-snap-4-5 = pkgs.runCommand "check-inventory-snap-4-5" snapEnv ''
        bash ${./snap-checks.sh} snap.4.5
        touch $out
      '';

      checks.inventory-snap-6-1 = pkgs.runCommand "check-inventory-snap-6-1" snapEnv ''
        bash ${./snap-checks.sh} snap.6.1
        touch $out
      '';

      checks.inventory-snap-6-2 = pkgs.runCommand "check-inventory-snap-6-2" snapEnv ''
        bash ${./snap-checks.sh} snap.6.2
        touch $out
      '';

      checks.inventory-snap-6-3 = pkgs.runCommand "check-inventory-snap-6-3" snapEnv ''
        bash ${./snap-checks.sh} snap.6.3
        touch $out
      '';

      checks.inventory-snap-8-1 = pkgs.runCommand "check-inventory-snap-8-1" snapEnv ''
        bash ${./snap-checks.sh} snap.8.1
        touch $out
      '';

      checks.inventory-snap-8-2 = pkgs.runCommand "check-inventory-snap-8-2" snapEnv ''
        bash ${./snap-checks.sh} snap.8.2
        touch $out
      '';

      # INVENTORY: wallpaper.4.4
      checks.inventory-wallpaper-4-4 = pkgs.runCommand "check-inventory-wallpaper-4-4" { } ''
        test -d ${wallpaperSet.directory}/builtin
        test -f ${wallpaperSet.selected}
        touch $out
      '';

      # INVENTORY: menu.1.1
      checks.inventory-menu-1-1 =
        assert mergedMenu ? learn;
        assert mergedMenu ? "learn.keybinds";
        assert mergedMenu.learn == menuFixture.learn;
        assert mergedMenu."learn.keybinds" == menuFixture."learn.keybinds";
        pkgs.runCommand "check-inventory-menu-1-1" { } ''
          touch $out
        '';

      checks.inventory-scripts-2-1 = pkgs.runCommand "check-inventory-scripts-2-1" docsEnv ''
        bash ${./docs-checks.sh} scripts.2.1
        touch $out
      '';

      checks.inventory-scripts-2-6 = pkgs.runCommand "check-inventory-scripts-2-6" docsEnv ''
        bash ${./docs-checks.sh} scripts.2.6
        touch $out
      '';

      checks.inventory-scripts-2-7 = pkgs.runCommand "check-inventory-scripts-2-7" docsEnv ''
        bash ${./docs-checks.sh} scripts.2.7
        touch $out
      '';

      checks.inventory-ci-1-2 = pkgs.runCommand "check-inventory-ci-1-2" docsEnv ''
        bash ${./docs-checks.sh} ci.1.2
        touch $out
      '';

      checks.inventory-ci-1-3 = pkgs.runCommand "check-inventory-ci-1-3" docsEnv ''
        bash ${./docs-checks.sh} ci.1.3
        touch $out
      '';

      checks.inventory-ci-2-2 = pkgs.runCommand "check-inventory-ci-2-2" docsEnv ''
        bash ${./docs-checks.sh} ci.2.2
        touch $out
      '';

      checks.inventory-ci-3-1 = pkgs.runCommand "check-inventory-ci-3-1" docsEnv ''
        bash ${./docs-checks.sh} ci.3.1
        touch $out
      '';

      checks.inventory-ci-3-2 = pkgs.runCommand "check-inventory-ci-3-2" docsEnv ''
        bash ${./docs-checks.sh} ci.3.2
        touch $out
      '';

      checks.inventory-ci-3-3 = pkgs.runCommand "check-inventory-ci-3-3" docsEnv ''
        bash ${./docs-checks.sh} ci.3.3
        touch $out
      '';

      checks.inventory-docs-16-1 = pkgs.runCommand "check-inventory-docs-16-1" docsEnv ''
        bash ${./docs-checks.sh} docs.16.1
        touch $out
      '';

      checks.inventory-docs-16-2 = pkgs.runCommand "check-inventory-docs-16-2" docsEnv ''
        bash ${./docs-checks.sh} docs.16.2
        touch $out
      '';

      checks.inventory-docs-16-3 = pkgs.runCommand "check-inventory-docs-16-3" docsEnv ''
        bash ${./docs-checks.sh} docs.16.3
        touch $out
      '';
    };
}
