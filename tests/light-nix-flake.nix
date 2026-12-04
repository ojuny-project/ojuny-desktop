{ self, inputs, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    let
      common = import ./light-nix-common.nix {
        inherit
          lib
          pkgs
          inputs
          self
          system
          ;
      };
      inherit (common)
        mkEval
        menuLib
        wallpaperPresets
        barPresets
        ;
      lock = builtins.fromJSON (builtins.readFile ../flake.lock);
      flakeSource = builtins.readFile ../flake.nix;
      menuSource = builtins.readFile ./menu-check.nix;
      wallpaperSource = builtins.readFile ./wallpaper-check.nix;
      snapSource = builtins.readFile ./snap-check.nix;

      expectedPresets = [
        "abstract"
        "city"
        "default"
        "floyd"
        "logo"
        "retro"
        "stripes"
        "waves"
      ];

      expectedBars = [
        "caelestia"
        "default"
        "goth"
        "none"
        "sidebar-left"
        "sidebar-right"
        "simple-bar"
        "simple-island"
        "status"
        "taskbar"
      ];

      mergedMenu =
        menuLib.merge
          {
            "learn.keybinds" = {
              icon = "keyboard";
              label = "Keybinds";
              action = "original";
            };
          }
          {
            "learn.keybinds" = {
              label = "Replacement";
              action = "replacement";
            };
          };
      mergedMenuJson = menuLib.toMenuJson mergedMenu;

      snapWrong =
        pkgs.runCommand "check-inventory-flake-7-2"
          {
            nativeBuildInputs = [
              pkgs.bash
              pkgs.jq
              pkgs.coreutils
              pkgs.gnused
            ];
          }
          ''
            cp ${../scripts/test-ojuny-snap.sh} ./harness.sh
            chmod u+w ./harness.sh
            sed -i 's/955 513/955 999/' ./harness.sh
            if bash ./harness.sh ${../lib/scripts/ojuny-snap.sh} > out.log 2>&1; then
              echo "the snap harness accepted a wrong geometry" >&2
              exit 1
            fi
            grep -q FAIL out.log
            touch $out
          '';

      importTreeList =
        path:
        lib.fileset.toList (
          lib.fileset.fileFilter (
            file: file.hasExt "nix" && file.name != "flake.nix" && !lib.hasPrefix "_" file.name
          ) path
        );
    in
    {
      # INVENTORY: flake.1.1
      checks.inventory-flake-1-1 = pkgs.runCommand "check-inventory-flake-1-1" { } ''
        test -x ${self.packages.${system}.default}/bin/ojuny-desktop
        touch $out
      '';

      # INVENTORY: flake.1.2
      checks.inventory-flake-1-2 = mkEval "flake.1.2" (
        builtins.all (name: (self.packages.${name}.default.drvPath or "") != "") (
          builtins.attrNames self.packages
        )
      );

      # INVENTORY: flake.1.3
      checks.inventory-flake-1-3 = mkEval "flake.1.3" (
        self.packages.${system}.default.meta.mainProgram == "ojuny-desktop"
        && lib.hasInfix "ojuny-desktop" (toString self.packages.${system}.default)
      );

      # INVENTORY: flake.2.1
      checks.inventory-flake-2-1 = pkgs.runCommand "check-inventory-flake-2-1" { } ''
        test -x ${self.packages.${system}.ojuny-WinMenu}/bin/ojuny-WinMenu
        touch $out
      '';

      # INVENTORY: flake.2.2
      checks.inventory-flake-2-2 = mkEval "flake.2.2" (
        self.packages.${system}.default.drvPath != self.packages.${system}.ojuny-WinMenu.drvPath
      );

      # INVENTORY: flake.4.3
      checks.inventory-flake-4-3 = mkEval "flake.4.3" (lib.hasInfix "checks.default" flakeSource);

      # INVENTORY: flake.5.4
      checks.inventory-flake-5-4 = mkEval "flake.5.4" (
        lib.hasInfix "\"label\":\"Replacement\"" mergedMenuJson
        && lib.hasInfix "\"action\":\"replacement\"" mergedMenuJson
        && lib.hasInfix "\"icon\":\"keyboard\"" mergedMenuJson
      );

      # INVENTORY: flake.5.5
      checks.inventory-flake-5-5 = mkEval "flake.5.5" (
        lib.hasInfix "check-ojuny-menu-extra-entries" menuSource
      );

      # INVENTORY: flake.6.3
      checks.inventory-flake-6-3 =
        let
          set = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
            presets = wallpaperPresets;
            colors = common.stylixColors.everforestDarkHard;
            userDirectory = null;
          };
        in
        pkgs.runCommand "check-inventory-flake-6-3" { } ''
          test -f ${set.directory}/builtin/default.png
          test -f ${set.directory}/builtin/city.png
          test -e ${set.directory}/builtin
          test ! -e ${set.directory}/user/fixture.png
          touch $out
        '';

      # INVENTORY: flake.6.4
      checks.inventory-flake-6-4 = mkEval "flake.6.4" (
        lib.hasInfix "check-ojuny-wallpaper-set" wallpaperSource
      );

      # INVENTORY: flake.7.2
      checks.inventory-flake-7-2 = snapWrong;

      # INVENTORY: flake.7.3
      checks.inventory-flake-7-3 = mkEval "flake.7.3" (
        lib.hasInfix "check-ojuny-snap-negative-origin" snapSource
      );

      # INVENTORY: flake.8.1
      checks.inventory-flake-8-1 = mkEval "flake.8.1" (
        builtins.attrNames self.hydraJobs.${system} == [
          "checks"
          "full"
        ]
        && lib.hasInfix "checks = self.checks" flakeSource
      );

      # INVENTORY: flake.9.1
      checks.inventory-flake-9-1 = mkEval "flake.9.1" (common.nixos.system.build.toplevel.drvPath != "");

      # INVENTORY: flake.9.2
      checks.inventory-flake-9-2 = mkEval "flake.9.2" (
        common.nixosOptions.desktop.ojuny.enable.default == false
      );

      # INVENTORY: flake.9.3
      checks.inventory-flake-9-3 =
        let
          disabled =
            (inputs.nixpkgs.lib.nixosSystem {
              inherit system;
              modules = [
                self.nixosModules.default
                ({ ... }: {
                  desktop.ojuny.enable = false;
                  system.stateVersion = "24.11";
                })
              ];
            }).config;
        in
        mkEval "flake.9.3" (
          !(builtins.any (p: lib.hasInfix "ojuny" (p.name or "")) disabled.environment.systemPackages)
          && !(disabled.systemd.user.services ? ojuny-config)
          && !(disabled.environment.etc ? "ojuny/snap.conf")
        );

      # INVENTORY: flake.10.1
      checks.inventory-flake-10-1 = mkEval "flake.10.1" (common.hmResult.activationPackage.drvPath != "");

      # INVENTORY: flake.10.2
      checks.inventory-flake-10-2 = mkEval "flake.10.2" (
        common.hmOptions.desktop.ojuny.enable.default == false
      );

      # INVENTORY: flake.11.1
      checks.inventory-flake-11-1 = mkEval "flake.11.1" (
        self.homeModules ? default && self.homeManagerModules ? default
      );

      # INVENTORY: flake.11.2
      checks.inventory-flake-11-2 =
        let
          homeCompat = { lib, ... }: {
            options.xdg.mime.defaultApplications = lib.mkOption {
              type = lib.types.attrsOf (lib.types.listOf lib.types.str);
              default = { };
            };
          };
          base = { ... }: {
            home.username = "fixture";
            home.homeDirectory = "/home/fixture";
            home.stateVersion = "24.11";
            desktop.ojuny.enable = true;
          };
          mk =
            module:
            (inputs.home-manager.lib.homeManagerConfiguration {
              pkgs = inputs.nixpkgs.legacyPackages.${system};
              modules = [
                module
                homeCompat
                base
              ];
            }).activationPackage.drvPath;
        in
        mkEval "flake.11.2" (mk self.homeModules.default == mk self.homeManagerModules.default);

      # INVENTORY: flake.12.1
      checks.inventory-flake-12-1 = mkEval "flake.12.1" (
        builtins.attrNames wallpaperPresets == expectedPresets
      );

      # INVENTORY: flake.12.2
      checks.inventory-flake-12-2 = mkEval "flake.12.2" (
        builtins.all (
          name:
          builtins.attrNames wallpaperPresets.${name} == [
            "file"
            "fills"
            "label"
          ]
        ) (builtins.attrNames wallpaperPresets)
      );

      # INVENTORY: flake.12.3
      checks.inventory-flake-12-3 = mkEval "flake.12.3" (
        builtins.isAttrs wallpaperPresets && builtins.attrNames wallpaperPresets == expectedPresets
      );

      # INVENTORY: flake.13.1
      checks.inventory-flake-13-1 = mkEval "flake.13.1" (
        builtins.attrNames barPresets.presets == expectedBars
      );

      # INVENTORY: flake.13.2
      checks.inventory-flake-13-2 = mkEval "flake.13.2" (
        builtins.all (name: barPresets.presets.${name}.rightClickAction == "none") expectedBars
      );

      # INVENTORY: flake.13.3
      checks.inventory-flake-13-3 = mkEval "flake.13.3" (
        builtins.isAttrs barPresets.customBase
        && barPresets.customBase ? leftWidgets
        && barPresets.customBase ? rightWidgets
      );

      # INVENTORY: flake.14.1
      checks.inventory-flake-14-1 = mkEval "flake.14.1" (
        builtins.all (name: (self.packages.${name}.default.drvPath or "") != "") (
          builtins.attrNames self.packages
        )
        && lib.hasInfix "checks.default" flakeSource
      );

      # INVENTORY: flake.14.2
      checks.inventory-flake-14-2 = mkEval "flake.14.2" (
        builtins.attrNames self.packages == [ "x86_64-linux" ]
      );

      # INVENTORY: flake.15.1
      checks.inventory-flake-15-1 = mkEval "flake.15.1" (
        let
          files = importTreeList ../modules;
        in
        files != [ ]
        && builtins.all (
          file: lib.hasSuffix ".nix" (toString file) && !lib.hasPrefix "_" (baseNameOf (toString file))
        ) files
      );

      # INVENTORY: flake.15.2
      checks.inventory-flake-15-2 = mkEval "flake.15.2" (importTreeList ../modules != [ ]);

      # INVENTORY: flake.15.3
      checks.inventory-flake-15-3 = mkEval "flake.15.3" (
        builtins.all (file: lib.hasSuffix ".nix" (toString file)) (importTreeList ../modules)
      );

      # INVENTORY: flake.16.1
      checks.inventory-flake-16-1 = mkEval "flake.16.1" (
        builtins.all (name: (lock.nodes.${name}.inputs.nixpkgs or [ ]) == [ "nixpkgs" ]) [
          "mangowm"
          "dux-shell"
          "dux-plugin-registry"
          "dux-gop"
          "dux-search"
          "dux-calendar"
          "dux-greeter"
          "dux-files"
          "stylix"
          "ojuny-login-splash"
        ]
      );

      # INVENTORY: flake.16.2
      checks.inventory-flake-16-2 = mkEval "flake.16.2" (
        (lock.nodes.flake-parts.inputs.nixpkgs-lib or [ ]) == [ "nixpkgs" ]
      );

      # INVENTORY: flake.16.3
      checks.inventory-flake-16-3 = mkEval "flake.16.3" (!(lock.nodes.nixpkgs ? follows));
    };
}
