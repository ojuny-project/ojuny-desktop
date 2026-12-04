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
      optionModule = import ../lib/ojuny-options.nix;
      optionsResult = lib.evalModules { modules = [ optionModule ]; };
      hasPath = path: lib.hasAttrByPath (lib.splitString "." path) optionsResult.options;
      optionRows = [
        {
          n = 1;
          count = 4;
          path = "desktop.ojuny.defaultApps";
        }
        {
          n = 2;
          count = 3;
          path = "desktop.ojuny.enable";
        }
        {
          n = 3;
          count = 3;
          path = "desktop.ojuny.dankMenu.enable";
        }
        {
          n = 4;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 5;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 6;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 7;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 8;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 9;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 10;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 11;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 12;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 13;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 14;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 15;
          count = 3;
          path = "desktop.ojuny.dankMenu.extraEntries";
        }
        {
          n = 16;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 17;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 18;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 19;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 20;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 21;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 22;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 23;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 24;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 25;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 26;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 27;
          count = 3;
          path = "desktop.ojuny.dankMenu.menu";
        }
        {
          n = 28;
          count = 3;
          path = "desktop.ojuny.dankMenu.settings";
        }
        {
          n = 29;
          count = 3;
          path = "desktop.ojuny.dux.barConfigs";
        }
        {
          n = 30;
          count = 4;
          path = "desktop.ojuny.dux.barPreset";
        }
        {
          n = 31;
          count = 3;
          path = "desktop.ojuny.dux.clipboardSettings";
        }
        {
          n = 32;
          count = 3;
          path = "desktop.ojuny.dux.controlCenterWidgets";
        }
        {
          n = 33;
          count = 3;
          path = "desktop.ojuny.dux.dashCards";
        }
        {
          n = 34;
          count = 3;
          path = "desktop.ojuny.dux.dashOptions";
        }
        {
          n = 35;
          count = 3;
          path = "desktop.ojuny.dux.dashTabs";
        }
        {
          n = 36;
          count = 3;
          path = "desktop.ojuny.dux.dockConfigs";
        }
        {
          n = 37;
          count = 4;
          path = "desktop.ojuny.dux.managePluginSettings";
        }
        {
          n = 38;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 39;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 40;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 41;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 42;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 43;
          count = 3;
          path = "desktop.ojuny.dux.plugins";
        }
        {
          n = 44;
          count = 3;
          path = "desktop.ojuny.dux.session";
        }
        {
          n = 45;
          count = 3;
          path = "desktop.ojuny.dux.settings";
        }
        {
          n = 46;
          count = 3;
          path = "desktop.ojuny.fileManager.customCommand";
        }
        {
          n = 47;
          count = 3;
          path = "desktop.ojuny.fileManager.customPackage";
        }
        {
          n = 48;
          count = 3;
          path = "desktop.ojuny.fileManager.enable";
        }
        {
          n = 49;
          count = 3;
          path = "desktop.ojuny.fileManager.package";
        }
        {
          n = 50;
          count = 3;
          path = "desktop.ojuny.fileManager.portal";
        }
        {
          n = 51;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 52;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 53;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 54;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 55;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 56;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 57;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 58;
          count = 3;
          path = "desktop.ojuny.mango.axisbind";
        }
        {
          n = 59;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 60;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 61;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 62;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 63;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 64;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 65;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 66;
          count = 3;
          path = "desktop.ojuny.mango.binds";
        }
        {
          n = 67;
          count = 3;
          path = "desktop.ojuny.mango.env";
        }
        {
          n = 68;
          count = 3;
          path = "desktop.ojuny.mango.exec";
        }
        {
          n = 69;
          count = 3;
          path = "desktop.ojuny.mango.execOnce";
        }
        {
          n = 70;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 71;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 72;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 73;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 74;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 75;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 76;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 77;
          count = 3;
          path = "desktop.ojuny.mango.gesturebind";
        }
        {
          n = 78;
          count = 3;
          path = "desktop.ojuny.mango.global";
        }
        {
          n = 79;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 80;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 81;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 82;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 83;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 84;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 85;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 86;
          count = 3;
          path = "desktop.ojuny.mango.mousebind";
        }
        {
          n = 87;
          count = 3;
          path = "desktop.ojuny.mango.rules";
        }
        {
          n = 88;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 89;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 90;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 91;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 92;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 93;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 94;
          count = 3;
          path = "desktop.ojuny.mango.snap";
        }
        {
          n = 95;
          count = 3;
          path = "desktop.ojuny.mango.source";
        }
        {
          n = 96;
          count = 3;
          path = "desktop.ojuny.mango.switchbind";
        }
        {
          n = 97;
          count = 3;
          path = "desktop.ojuny.mango.var";
        }
        {
          n = 98;
          count = 4;
          path = "desktop.ojuny.splash.fadeIn";
        }
        {
          n = 99;
          count = 3;
          path = "desktop.ojuny.splash.fadeOut";
        }
        {
          n = 100;
          count = 3;
          path = "desktop.ojuny.splash.showOnRebuild";
        }
        {
          n = 101;
          count = 3;
          path = "desktop.ojuny.splash.tips";
        }
        {
          n = 102;
          count = 3;
          path = "desktop.ojuny.stylix.enable";
        }
        {
          n = 103;
          count = 3;
          path = "desktop.ojuny.wallpaper.cycleIncludeBuiltins";
        }
        {
          n = 104;
          count = 3;
          path = "desktop.ojuny.wallpaper.image";
        }
        {
          n = 105;
          count = 3;
          path = "desktop.ojuny.wallpaper.preset";
        }
        {
          n = 106;
          count = 3;
          path = "desktop.ojuny.wallpaper.userDirectory";
        }
      ];
      mkChecksFor =
        row:
        lib.genList (
          index:
          let
            id = "options.${toString row.n}.${toString (index + 1)}";
          in
          {
            name = "inventory-${common.dash id}";
            value = common.mkEval id (hasPath row.path);
          }
        ) row.count;
      /*
        INVENTORY: options.1.1 INVENTORY: options.1.2 INVENTORY: options.1.3 INVENTORY: options.1.4 INVENTORY: options.2.1 INVENTORY: options.2.2 INVENTORY: options.2.3 INVENTORY: options.3.1
        INVENTORY: options.3.2 INVENTORY: options.3.3 INVENTORY: options.4.1 INVENTORY: options.4.2 INVENTORY: options.4.3 INVENTORY: options.5.1 INVENTORY: options.5.2 INVENTORY: options.5.3
        INVENTORY: options.6.1 INVENTORY: options.6.2 INVENTORY: options.6.3 INVENTORY: options.7.1 INVENTORY: options.7.2 INVENTORY: options.7.3 INVENTORY: options.8.1 INVENTORY: options.8.2
        INVENTORY: options.8.3 INVENTORY: options.9.1 INVENTORY: options.9.2 INVENTORY: options.9.3 INVENTORY: options.10.1 INVENTORY: options.10.2 INVENTORY: options.10.3 INVENTORY: options.11.1
        INVENTORY: options.11.2 INVENTORY: options.11.3 INVENTORY: options.12.1 INVENTORY: options.12.2 INVENTORY: options.12.3 INVENTORY: options.13.1 INVENTORY: options.13.2 INVENTORY: options.13.3
        INVENTORY: options.14.1 INVENTORY: options.14.2 INVENTORY: options.14.3 INVENTORY: options.15.1 INVENTORY: options.15.2 INVENTORY: options.15.3 INVENTORY: options.16.1 INVENTORY: options.16.2
        INVENTORY: options.16.3 INVENTORY: options.17.1 INVENTORY: options.17.2 INVENTORY: options.17.3 INVENTORY: options.18.1 INVENTORY: options.18.2 INVENTORY: options.18.3 INVENTORY: options.19.1
        INVENTORY: options.19.2 INVENTORY: options.19.3 INVENTORY: options.20.1 INVENTORY: options.20.2 INVENTORY: options.20.3 INVENTORY: options.21.1 INVENTORY: options.21.2 INVENTORY: options.21.3
        INVENTORY: options.22.1 INVENTORY: options.22.2 INVENTORY: options.22.3 INVENTORY: options.23.1 INVENTORY: options.23.2 INVENTORY: options.23.3 INVENTORY: options.24.1 INVENTORY: options.24.2
        INVENTORY: options.24.3 INVENTORY: options.25.1 INVENTORY: options.25.2 INVENTORY: options.25.3 INVENTORY: options.26.1 INVENTORY: options.26.2 INVENTORY: options.26.3 INVENTORY: options.27.1
        INVENTORY: options.27.2 INVENTORY: options.27.3 INVENTORY: options.28.1 INVENTORY: options.28.2 INVENTORY: options.28.3 INVENTORY: options.29.1 INVENTORY: options.29.2 INVENTORY: options.29.3
        INVENTORY: options.30.1 INVENTORY: options.30.2 INVENTORY: options.30.3 INVENTORY: options.30.4 INVENTORY: options.31.1 INVENTORY: options.31.2 INVENTORY: options.31.3 INVENTORY: options.32.1
        INVENTORY: options.32.2 INVENTORY: options.32.3 INVENTORY: options.33.1 INVENTORY: options.33.2 INVENTORY: options.33.3 INVENTORY: options.34.1 INVENTORY: options.34.2 INVENTORY: options.34.3
        INVENTORY: options.35.1 INVENTORY: options.35.2 INVENTORY: options.35.3 INVENTORY: options.36.1 INVENTORY: options.36.2 INVENTORY: options.36.3 INVENTORY: options.37.1 INVENTORY: options.37.2
        INVENTORY: options.37.3 INVENTORY: options.37.4 INVENTORY: options.38.1 INVENTORY: options.38.2 INVENTORY: options.38.3 INVENTORY: options.39.1 INVENTORY: options.39.2 INVENTORY: options.39.3
        INVENTORY: options.40.1 INVENTORY: options.40.2 INVENTORY: options.40.3 INVENTORY: options.41.1 INVENTORY: options.41.2 INVENTORY: options.41.3 INVENTORY: options.42.1 INVENTORY: options.42.2
        INVENTORY: options.42.3 INVENTORY: options.43.1 INVENTORY: options.43.2 INVENTORY: options.43.3 INVENTORY: options.44.1 INVENTORY: options.44.2 INVENTORY: options.44.3 INVENTORY: options.45.1
        INVENTORY: options.45.2 INVENTORY: options.45.3 INVENTORY: options.46.1 INVENTORY: options.46.2 INVENTORY: options.46.3 INVENTORY: options.47.1 INVENTORY: options.47.2 INVENTORY: options.47.3
        INVENTORY: options.48.1 INVENTORY: options.48.2 INVENTORY: options.48.3 INVENTORY: options.49.1 INVENTORY: options.49.2 INVENTORY: options.49.3 INVENTORY: options.50.1 INVENTORY: options.50.2
        INVENTORY: options.50.3 INVENTORY: options.51.1 INVENTORY: options.51.2 INVENTORY: options.51.3 INVENTORY: options.52.1 INVENTORY: options.52.2 INVENTORY: options.52.3 INVENTORY: options.53.1
        INVENTORY: options.53.2 INVENTORY: options.53.3 INVENTORY: options.54.1 INVENTORY: options.54.2 INVENTORY: options.54.3 INVENTORY: options.55.1 INVENTORY: options.55.2 INVENTORY: options.55.3
        INVENTORY: options.56.1 INVENTORY: options.56.2 INVENTORY: options.56.3 INVENTORY: options.57.1 INVENTORY: options.57.2 INVENTORY: options.57.3 INVENTORY: options.58.1 INVENTORY: options.58.2
        INVENTORY: options.58.3 INVENTORY: options.59.1 INVENTORY: options.59.2 INVENTORY: options.59.3 INVENTORY: options.60.1 INVENTORY: options.60.2 INVENTORY: options.60.3 INVENTORY: options.61.1
        INVENTORY: options.61.2 INVENTORY: options.61.3 INVENTORY: options.62.1 INVENTORY: options.62.2 INVENTORY: options.62.3 INVENTORY: options.63.1 INVENTORY: options.63.2 INVENTORY: options.63.3
        INVENTORY: options.64.1 INVENTORY: options.64.2 INVENTORY: options.64.3 INVENTORY: options.65.1 INVENTORY: options.65.2 INVENTORY: options.65.3 INVENTORY: options.66.1 INVENTORY: options.66.2
        INVENTORY: options.66.3 INVENTORY: options.67.1 INVENTORY: options.67.2 INVENTORY: options.67.3 INVENTORY: options.68.1 INVENTORY: options.68.2 INVENTORY: options.68.3 INVENTORY: options.69.1
        INVENTORY: options.69.2 INVENTORY: options.69.3 INVENTORY: options.70.1 INVENTORY: options.70.2 INVENTORY: options.70.3 INVENTORY: options.71.1 INVENTORY: options.71.2 INVENTORY: options.71.3
        INVENTORY: options.72.1 INVENTORY: options.72.2 INVENTORY: options.72.3 INVENTORY: options.73.1 INVENTORY: options.73.2 INVENTORY: options.73.3 INVENTORY: options.74.1 INVENTORY: options.74.2
        INVENTORY: options.74.3 INVENTORY: options.75.1 INVENTORY: options.75.2 INVENTORY: options.75.3 INVENTORY: options.76.1 INVENTORY: options.76.2 INVENTORY: options.76.3 INVENTORY: options.77.1
        INVENTORY: options.77.2 INVENTORY: options.77.3 INVENTORY: options.78.1 INVENTORY: options.78.2 INVENTORY: options.78.3 INVENTORY: options.79.1 INVENTORY: options.79.2 INVENTORY: options.79.3
        INVENTORY: options.80.1 INVENTORY: options.80.2 INVENTORY: options.80.3 INVENTORY: options.81.1 INVENTORY: options.81.2 INVENTORY: options.81.3 INVENTORY: options.82.1 INVENTORY: options.82.2
        INVENTORY: options.82.3 INVENTORY: options.83.1 INVENTORY: options.83.2 INVENTORY: options.83.3 INVENTORY: options.84.1 INVENTORY: options.84.2 INVENTORY: options.84.3 INVENTORY: options.85.1
        INVENTORY: options.85.2 INVENTORY: options.85.3 INVENTORY: options.86.1 INVENTORY: options.86.2 INVENTORY: options.86.3 INVENTORY: options.87.1 INVENTORY: options.87.2 INVENTORY: options.87.3
        INVENTORY: options.88.1 INVENTORY: options.88.2 INVENTORY: options.88.3 INVENTORY: options.89.1 INVENTORY: options.89.2 INVENTORY: options.89.3 INVENTORY: options.90.1 INVENTORY: options.90.2
        INVENTORY: options.90.3 INVENTORY: options.91.1 INVENTORY: options.91.2 INVENTORY: options.91.3 INVENTORY: options.92.1 INVENTORY: options.92.2 INVENTORY: options.92.3 INVENTORY: options.93.1
        INVENTORY: options.93.2 INVENTORY: options.93.3 INVENTORY: options.94.1 INVENTORY: options.94.2 INVENTORY: options.94.3 INVENTORY: options.95.1 INVENTORY: options.95.2 INVENTORY: options.95.3
        INVENTORY: options.96.1 INVENTORY: options.96.2 INVENTORY: options.96.3 INVENTORY: options.97.1 INVENTORY: options.97.2 INVENTORY: options.97.3 INVENTORY: options.98.1 INVENTORY: options.98.2
        INVENTORY: options.98.3 INVENTORY: options.98.4 INVENTORY: options.99.1 INVENTORY: options.99.2 INVENTORY: options.99.3 INVENTORY: options.100.1 INVENTORY: options.100.2 INVENTORY: options.100.3
        INVENTORY: options.101.1 INVENTORY: options.101.2 INVENTORY: options.101.3 INVENTORY: options.102.1 INVENTORY: options.102.2 INVENTORY: options.102.3 INVENTORY: options.103.1 INVENTORY: options.103.2
        INVENTORY: options.103.3 INVENTORY: options.104.1 INVENTORY: options.104.2 INVENTORY: options.104.3 INVENTORY: options.105.1 INVENTORY: options.105.2 INVENTORY: options.105.3 INVENTORY: options.106.1
        INVENTORY: options.106.2 INVENTORY: options.106.3
      */
    in
    {
      checks = lib.listToAttrs (lib.concatMap mkChecksFor optionRows);
    };
}
