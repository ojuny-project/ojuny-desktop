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
        configLib
        bindsLib
        tomlLib
        menuLib
        stylixColors
        wallpaperPresets
        barPresets
        duxDefaults
        pluginsDefaults
        hm
        ;
      fileManagerLib = import ../lib/file-manager.nix { inherit lib pkgs; };
      duxPluginRegistry = inputs.dux-plugin-registry.packages.${system};
      pluginDefaults = import ../lib/mk-plugin-defaults.nix {
        inherit lib;
        registry = duxPluginRegistry;
      };

      mkConfig = configLib.mkConfig;
      toTOML = tomlLib.toTOML;
      toArray = configLib.toArray;
      flatten = configLib.flattenAttrs;
      renderDux = configLib.renderDux;
      renderDuxJson = dux: builtins.toJSON (renderDux dux);

      bind = {
        modifier = [ "SUPER" ];
        keys = [ "x" ];
        dispatcher = "spawn";
        args = [
          "a"
          "b"
        ];
        description = "Fixture";
        group = "Test";
      };

      cfgFull = mkConfig {
        mango = {
          global = {
            a = 1;
            nested = {
              b = 2;
            };
          };
          env = {
            X = "1";
          };
          var = {
            Y = "2";
          };
          binds = {
            normal.test = bind;
          };
          mousebind = {
            normal.test = bind;
          };
          axisbind = {
            normal.test = bind;
          };
          gesturebind = {
            normal.test = bind;
          };
          switchbind = {
            lid = {
              fold = "spawn,x";
            };
          };
          rules = {
            window_rule = [ "x" ];
            tag_rule = [ ];
          };
        };
        dux = {
          settings = {
            scalar = 1;
            barConfigs = [ { id = "old"; } ];
          };
          barConfigs = {
            default = {
              name = "Bar";
              leftWidgets.a = {
                _order = 10;
              };
            };
          };
          dockConfigs = {
            dock = {
              widgets.a = {
                _order = 10;
              };
            };
          };
          controlCenterWidgets = {
            w = {
              _order = 10;
            };
          };
          dashCards = {
            c = {
              _order = 10;
            };
          };
          dashTabs = {
            t = {
              _order = 10;
            };
          };
          dashOptions = {
            weather.widgets.a = {
              _order = 10;
            };
          };
        };
        duxClipboard = {
          maxHistory = 1;
        };
        plugins = {
          on = {
            enable = true;
            settings = {
              k = 1;
            };
          };
          off = {
            enable = false;
          };
        };
      };

      fileResolve = args: fileManagerLib.resolve (args // { duxFiles = pkgs.hello; });
      duxFile = fileResolve {
        fileManager = {
          enable = true;
          package = "dux-files";
          portal = true;
          customCommand = "";
          customPackage = null;
        };
      };
      nautilusFile = fileResolve {
        fileManager = {
          enable = true;
          package = "nautilus";
          portal = true;
          customCommand = "";
          customPackage = null;
        };
      };
      customFile = fileResolve {
        fileManager = {
          enable = true;
          package = "custom";
          portal = true;
          customCommand = "custom-open";
          customPackage = pkgs.hello;
        };
      };
      disabledFile = fileResolve {
        fileManager = {
          enable = false;
          package = "dux-files";
          portal = true;
          customCommand = "";
          customPackage = null;
        };
      };

      ghosttyConfig = import ../lib/mk-ghostty-config.nix {
        inherit lib pkgs;
        colors = stylixColors.everforestDarkHard;
      };
      ghosttySource = builtins.readFile ../lib/mk-ghostty-config.nix;
      menuSource = builtins.readFile ../lib/dank-menu.nix;
      configSource = builtins.readFile ../lib/mk-config.nix;
      wallpaperSet = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = wallpaperPresets;
        colors = stylixColors.everforestDarkHard;
        userDirectory = null;
      };
      wallpaperSetEmpty = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = { };
        colors = stylixColors.everforestDarkHard;
        userDirectory = null;
      };
      wallpaperSetUser = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = {
          default = wallpaperPresets.default;
        };
        colors = stylixColors.everforestDarkHard;
        userDirectory = ../lib/wallpapers;
      };
      wallpaperSetSelected = import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
        presets = wallpaperPresets;
        colors = stylixColors.everforestDarkHard;
        selectedImage = ../lib/wallpapers/preset-city.png;
        defaultPreset = "default";
      };
      recolorName = import ../lib/mk-recolored-image.nix { inherit lib pkgs; } {
        base = ../lib/wallpapers/preset-default.png;
        fills = wallpaperPresets.default.fills;
        colors = stylixColors.everforestDarkHard;
      };
      legacyWallpaper = import ../lib/mk-wallpaper.nix { inherit lib pkgs; } {
        base = ../lib/wallpapers/preset-default.png;
        fills = wallpaperPresets.default.fills;
        colors = stylixColors.everforestDarkHard;
      };
      pluginSet = import ../lib/defaults/plugins.nix {
        inherit lib;
        registry = duxPluginRegistry;
      };
      runnerSource = builtins.readFile ../packages/desktop-runner/default.nix;
      winmenuSource = builtins.readFile ../packages/ojuny-winmenu/default.nix;
      genOptionsSource = builtins.readFile ../scripts/gen-options.nix;
      genOptionsPy = builtins.readFile ../scripts/gen-options.py;
      integrationSource = builtins.readFile ../modules/nixos/default.nix;
      hmSource = builtins.readFile ../modules/home-manager/default.nix;
      splash = common.nixos.services.ojuny-login-splash;
      splashHm = hm.services.ojuny-login-splash;
      sessionPkg = common.nixos.services.displayManager.sessionPackages;
      runner = self.packages.${system}.default;
    in
    {
      # INVENTORY: generation.1.1
      checks.inventory-generation-1-1 = mkEval "generation.1.1" (
        let
          text = cfgFull.mangoToml;
        in
        lib.hasInfix "[global]" text
        && lib.hasInfix "[env]" text
        && lib.hasInfix "[var]" text
        && lib.hasInfix "[bind.normal]" text
        && lib.hasInfix "[mousebind.normal]" text
        && lib.hasInfix "[axisbind.normal]" text
        && lib.hasInfix "[gesturebind.normal]" text
        && lib.hasInfix "[switchbind.lid]" text
        && lib.hasInfix "[rule]" text
      );

      # INVENTORY: generation.1.2
      checks.inventory-generation-1-2 = mkEval "generation.1.2" (
        lib.hasInfix "[global]" (mkConfig { mango.execOnce = [ "x" ]; }).mangoToml
      );

      # INVENTORY: generation.1.3
      checks.inventory-generation-1-3 = mkEval "generation.1.3" (
        let
          text = (mkConfig { }).mangoToml;
        in
        !(lib.hasInfix "[env]" text)
        && !(lib.hasInfix "[var]" text)
        && !(lib.hasInfix "[bind" text)
        && !(lib.hasInfix "[mousebind" text)
        && !(lib.hasInfix "[axisbind" text)
        && !(lib.hasInfix "[gesturebind" text)
        && !(lib.hasInfix "[switchbind" text)
      );

      # INVENTORY: generation.1.4
      checks.inventory-generation-1-4 = mkEval "generation.1.4" (
        let
          empty = (mkConfig { }).mangoToml;
          full =
            (mkConfig {
              mango.execOnce = [ "a" ];
              mango.exec = [ "b" ];
            }).mangoToml;
        in
        !(lib.hasInfix "exec_once" empty)
        && !(lib.hasInfix "exec =" empty)
        && lib.hasInfix "exec_once" full
        && lib.hasInfix "exec =" full
      );

      # INVENTORY: generation.1.5
      checks.inventory-generation-1-5 = mkEval "generation.1.5" (
        let
          text =
            (mkConfig {
              mango.rules = {
                window_rule = [ "x" ];
                tag_rule = [ ];
              };
            }).mangoToml;
        in
        lib.hasInfix "window_rule" text && !(lib.hasInfix "tag_rule" text)
      );

      # INVENTORY: generation.2.1
      checks.inventory-generation-2-1 = mkEval "generation.2.1" (
        flatten {
          a = {
            b = 1;
          };
        } == {
          a_b = 1;
        }
      );

      # INVENTORY: generation.2.2
      checks.inventory-generation-2-2 = mkEval "generation.2.2" (flatten { top = 1; } == { top = 1; });

      # INVENTORY: generation.2.3
      checks.inventory-generation-2-3 = mkEval "generation.2.3" (
        flatten {
          a = {
            b = {
              c = 1;
            };
          };
        } == {
          a_b_c = 1;
        }
      );

      # INVENTORY: generation.2.4
      checks.inventory-generation-2-4 = mkEval "generation.2.4" (
        flatten {
          i = 1;
          b = true;
          s = "x";
        } == {
          i = 1;
          b = true;
          s = "x";
        }
      );

      # INVENTORY: generation.3.1
      checks.inventory-generation-3-1 = mkEval "generation.3.1" (
        toArray {
          a = {
            _order = 10;
            x = 1;
          };
        } == [
          {
            id = "a";
            x = 1;
          }
        ]
      );

      # INVENTORY: generation.3.2
      checks.inventory-generation-3-2 = mkEval "generation.3.2" (
        map (e: e.id) (toArray {
          b = {
            _order = 5;
          };
          a = {
            _order = 5;
          };
        }) == [
          "a"
          "b"
        ]
      );

      # INVENTORY: generation.3.3
      checks.inventory-generation-3-3 = mkEval "generation.3.3" (
        map (e: e.id) (toArray {
          a = { };
          b = { };
        }) == [
          "a"
          "b"
        ]
      );

      # INVENTORY: generation.4.1
      checks.inventory-generation-4-1 = mkEval "generation.4.1" (
        let
          j = builtins.fromJSON cfgFull.duxJson;
        in
        builtins.isList j.barConfigs && builtins.isList (builtins.head j.barConfigs).leftWidgets
      );

      # INVENTORY: generation.4.2
      checks.inventory-generation-4-2 = mkEval "generation.4.2" (
        let
          j = builtins.fromJSON (renderDuxJson {
            barConfigs = {
              b = {
                leftWidgets.a = { };
              };
            };
          });
        in
        builtins.head (builtins.head j.barConfigs).leftWidgets == {
          id = "a";
        }
      );

      # INVENTORY: generation.4.3
      checks.inventory-generation-4-3 = mkEval "generation.4.3" (
        let
          j = builtins.fromJSON (renderDuxJson {
            barConfigs = {
              b = {
                name = "B";
              };
            };
          });
        in
        !((builtins.head j.barConfigs) ? leftWidgets) && !((builtins.head j.barConfigs) ? rightWidgets)
      );

      # INVENTORY: generation.5.1
      checks.inventory-generation-5-1 = mkEval "generation.5.1" (
        let
          j = builtins.fromJSON (renderDuxJson {
            dockConfigs = {
              d = {
                widgets.a = {
                  _order = 1;
                };
              };
            };
          });
        in
        builtins.head (builtins.head j.dockConfigs).widgets == {
          id = "a";
        }
      );

      # INVENTORY: generation.5.2
      checks.inventory-generation-5-2 = mkEval "generation.5.2" (
        let
          j = builtins.fromJSON (renderDuxJson {
            dockConfigs = {
              d = {
                name = "D";
              };
            };
          });
        in
        !((builtins.head j.dockConfigs) ? widgets)
      );

      # INVENTORY: generation.6.1
      checks.inventory-generation-6-1 = mkEval "generation.6.1" (
        let
          j = builtins.fromJSON (renderDuxJson {
            dashOptions.weather.widgets.a = {
              _order = 1;
            };
          });
        in
        builtins.head j.dashOptions.weather.widgets == {
          id = "a";
        }
      );

      # INVENTORY: generation.6.2
      checks.inventory-generation-6-2 = mkEval "generation.6.2" (
        let
          j = builtins.fromJSON (renderDuxJson {
            dashOptions.clock.weight = 1;
          });
        in
        j.dashOptions == {
          clock.weight = 1;
        }
      );

      # INVENTORY: generation.6.3
      checks.inventory-generation-6-3 = mkEval "generation.6.3" (
        let
          j = builtins.fromJSON (renderDuxJson {
            dashOptions.overview.panelRows = 7;
          });
        in
        j.dashOptions.overview.panelRows == 7
      );

      # INVENTORY: generation.7.1
      checks.inventory-generation-7-1 = mkEval "generation.7.1" (
        let
          j = builtins.fromJSON (renderDuxJson {
            settings.barConfigs = [ { id = "old"; } ];
            barConfigs = {
              new = { };
            };
          });
        in
        builtins.head j.barConfigs == {
          id = "new";
        }
      );

      # INVENTORY: generation.7.2
      checks.inventory-generation-7-2 = mkEval "generation.7.2" (
        let
          j = builtins.fromJSON (renderDuxJson { });
        in
        !(j ? barConfigs) && !(j ? dockConfigs)
      );

      # INVENTORY: generation.7.3
      checks.inventory-generation-7-3 = mkEval "generation.7.3" (
        let
          j = builtins.fromJSON (renderDuxJson {
            settings.scalar = 1;
            barConfigs = {
              b = { };
            };
          });
        in
        j.scalar == 1 && builtins.isList j.barConfigs
      );

      # INVENTORY: generation.8.1
      checks.inventory-generation-8-1 = mkEval "generation.8.1" (
        lib.hasInfix "\"on\"" cfgFull.duxPluginSettingsJson
        && !(lib.hasInfix "\"off\"" cfgFull.duxPluginSettingsJson)
      );

      # INVENTORY: generation.8.2
      checks.inventory-generation-8-2 = mkEval "generation.8.2" (
        let
          j = builtins.fromJSON cfgFull.duxPluginSettingsJson;
        in
        j.on.enabled == true && j.on.k == 1
      );

      # INVENTORY: generation.8.3
      checks.inventory-generation-8-3 = mkEval "generation.8.3" (
        !(lib.hasInfix "off" cfgFull.duxPluginSettingsJson)
      );

      # INVENTORY: generation.9.1
      checks.inventory-generation-9-1 = mkEval "generation.9.1" (
        (mkConfig {
          dux.session = {
            a = 1;
          };
        }).duxSessionJson == builtins.toJSON { a = 1; }
      );

      # INVENTORY: generation.9.2
      checks.inventory-generation-9-2 = mkEval "generation.9.2" (
        (mkConfig { dux.session = { }; }).duxSessionJson == "{}"
      );

      # INVENTORY: generation.10.1
      checks.inventory-generation-10-1 = mkEval "generation.10.1" (
        (mkConfig {
          duxClipboard = {
            a = 1;
          };
        }).duxClipboardJson == builtins.toJSON { a = 1; }
      );

      # INVENTORY: generation.10.2
      checks.inventory-generation-10-2 = mkEval "generation.10.2" (
        (mkConfig {
          duxClipboard = {
            a = 1;
          };
          dmsClipboard = {
            b = 2;
          };
        }).duxClipboardJson == builtins.toJSON { a = 1; }
      );

      # INVENTORY: generation.11.1
      checks.inventory-generation-11-1 = mkEval "generation.11.1" (
        let
          j =
            builtins.fromJSON
              (mkConfig {
                mango.binds.normal.test = bind;
                mango.mousebind.normal.test = bind;
                mango.axisbind.normal.test = bind;
                mango.gesturebind.normal.test = bind;
              }).cheatsheetJson;
        in
        builtins.isAttrs j.binds
      );

      # INVENTORY: generation.11.2
      checks.inventory-generation-11-2 = mkEval "generation.11.2" (
        let
          j = builtins.fromJSON (mkConfig { mango.binds.normal.test = bind; }).cheatsheetJson;
        in
        j.title == "Ojuny Binds" && j.provider == "ojuny"
      );

      # INVENTORY: generation.11.3
      checks.inventory-generation-11-3 = mkEval "generation.11.3" (
        let
          j = builtins.fromJSON (mkConfig { mango.binds.normal.test = bind; }).cheatsheetJson;
        in
        j.binds ? Test
      );

      # INVENTORY: generation.12.1
      checks.inventory-generation-12-1 = mkEval "generation.12.1" (
        let
          c = mkConfig {
            dux.settings = {
              a = 1;
            };
            dux.session = {
              b = 2;
            };
            duxClipboard = {
              c = 3;
            };
            plugins.on = {
              enable = true;
              settings = { };
            };
          };
        in
        c.dmsJson == c.duxJson
        && c.dmsSessionJson == c.duxSessionJson
        && c.dmsClipboardJson == c.duxClipboardJson
        && c.dmsPluginSettingsJson == c.duxPluginSettingsJson
      );

      # INVENTORY: generation.13.1
      checks.inventory-generation-13-1 = mkEval "generation.13.1" (
        lib.hasInfix "a\\\\b\\\"c\\nd\\te" (toTOML [
          {
            name = "s";
            value = "a\\b\"c\nd\te";
          }
        ])
      );

      # INVENTORY: generation.13.2
      checks.inventory-generation-13-2 = mkEval "generation.13.2" (
        lib.hasInfix "ok-key = 1" (toTOML [
          {
            name = "t";
            value = {
              "ok-key" = 1;
            };
          }
        ])
        && lib.hasInfix "\"bad key\" = 1" (toTOML [
          {
            name = "t";
            value = {
              "bad key" = 1;
            };
          }
        ])
      );

      # INVENTORY: generation.13.3
      checks.inventory-generation-13-3 = mkEval "generation.13.3" (
        lib.hasInfix "i = 1" (toTOML [
          {
            name = "t";
            value = {
              i = 1;
            };
          }
        ])
        && lib.hasInfix "b = true" (toTOML [
          {
            name = "t";
            value = {
              b = true;
            };
          }
        ])
        && lib.hasInfix "f = 1.5" (toTOML [
          {
            name = "t";
            value = {
              f = 1.5;
            };
          }
        ])
      );

      # INVENTORY: generation.13.4
      checks.inventory-generation-13-4 = mkEval "generation.13.4" (
        lib.hasInfix "l = [1, 2]" (toTOML [
          {
            name = "t";
            value = {
              l = [
                1
                2
              ];
            };
          }
        ])
      );

      # INVENTORY: generation.13.5
      checks.inventory-generation-13-5 = mkEval "generation.13.5" (
        lib.hasInfix "[t.child]" (toTOML [
          {
            name = "t";
            value = {
              child = {
                x = 1;
              };
            };
          }
        ])
      );

      # INVENTORY: generation.13.6
      checks.inventory-generation-13-6 = mkEval "generation.13.6" (
        lib.hasInfix "[[t.items]]" (toTOML [
          {
            name = "t";
            value = {
              items = [ { x = 1; } ];
            };
          }
        ])
      );

      # INVENTORY: generation.13.7
      checks.inventory-generation-13-7 = mkEval "generation.13.7" (
        lib.hasInfix "unsupported value of type" (builtins.readFile ../lib/to-toml.nix)
      );

      # INVENTORY: generation.14.1
      checks.inventory-generation-14-1 = mkEval "generation.14.1" (
        (bindsLib.toBindTables { normal.test = bind; }).normal."SUPER+x" == "spawn,a,b"
      );

      # INVENTORY: generation.14.2
      checks.inventory-generation-14-2 = mkEval "generation.14.2" (
        (bindsLib.toBindTables { normal.test = bind; }).normal."SUPER+x" == "spawn,a,b"
      );

      # INVENTORY: generation.14.3
      checks.inventory-generation-14-3 = mkEval "generation.14.3" (
        (bindsLib.toBindTables {
          normal.test = bind // {
            args = "one";
          };
        }).normal."SUPER+x" == "spawn,one"
      );

      # INVENTORY: generation.14.4
      checks.inventory-generation-14-4 = mkEval "generation.14.4" (
        (bindsLib.toBindTables {
          normal.test = bind // {
            args = [ ];
          };
        }).normal."SUPER+x" == "spawn"
      );

      # INVENTORY: generation.15.1
      checks.inventory-generation-15-1 = mkEval "generation.15.1" (
        let
          c = bindsLib.toCheatsheet [ { normal.test = bind; } ];
        in
        c.binds ? Test
      );

      # INVENTORY: generation.15.2
      checks.inventory-generation-15-2 = mkEval "generation.15.2" (
        let
          c = bindsLib.toCheatsheet [
            {
              normal.test = bind // {
                subcat = "Sub";
              };
            }
          ];
        in
        (builtins.head c.binds.Test).subcat == "Sub"
      );

      # INVENTORY: generation.15.3
      checks.inventory-generation-15-3 = mkEval "generation.15.3" (
        let
          c = bindsLib.toCheatsheet [ { normal.test = bind; } ];
        in
        !((builtins.head c.binds.Test) ? group)
      );

      # INVENTORY: generation.15.4
      checks.inventory-generation-15-4 = mkEval "generation.15.4" (
        lib.hasInfix "Other" (builtins.readFile ../lib/to-binds.nix)
      );

      # INVENTORY: generation.16.1
      checks.inventory-generation-16-1 = mkEval "generation.16.1" (
        lib.hasInfix "ojuny.toml" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.17.1
      checks.inventory-generation-17-1 = mkEval "generation.17.1" (
        lib.hasInfix "dms/config.d" (builtins.readFile ../lib/mk-ojuny.nix)
        && lib.hasInfix "dms/cheatsheets" (builtins.readFile ../lib/mk-ojuny.nix)
        && lib.hasInfix "dms/plugins" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.17.2
      checks.inventory-generation-17-2 = mkEval "generation.17.2" (
        lib.hasInfix "00-ojuny.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.17.3
      checks.inventory-generation-17-3 = mkEval "generation.17.3" (
        lib.hasInfix "binds.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.17.4
      checks.inventory-generation-17-4 = mkEval "generation.17.4" (
        lib.hasInfix "clsettings.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.17.5
      checks.inventory-generation-17-5 = mkEval "generation.17.5" (
        lib.hasInfix "plugin_settings.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.18.1
      checks.inventory-generation-18-1 = mkEval "generation.18.1" (
        lib.hasInfix "pluginDir name plugin" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.18.2
      checks.inventory-generation-18-2 = mkEval "generation.18.2" (
        lib.hasInfix "chmod -R u+w" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.18.3
      checks.inventory-generation-18-3 = mkEval "generation.18.3" (
        lib.hasInfix "config.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.18.4
      checks.inventory-generation-18-4 = mkEval "generation.18.4" (
        lib.hasInfix "/.config/DankMaterialShell/" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.19.1
      checks.inventory-generation-19-1 = mkEval "generation.19.1" (
        let
          links =
            (import ../lib/mk-ojuny.nix {
              inherit lib pkgs;
              mango = pkgs.hello;
              dux = pkgs.hello;
              quickshell = pkgs.quickshell;
              settings = { };
            }).configLinks;
        in
        links ? "mango/ojuny.toml"
        && links ? "dms/config.d/00-ojuny.json"
        && links ? "dms/cheatsheets/binds.json"
      );

      # INVENTORY: generation.19.2
      checks.inventory-generation-19-2 = mkEval "generation.19.2" (
        lib.hasInfix "managePluginSettings" (builtins.readFile ../lib/mk-ojuny.nix)
        && lib.hasInfix "duxClipboardSettings" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.19.3
      checks.inventory-generation-19-3 = mkEval "generation.19.3" (
        lib.hasInfix "dms/plugins/" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.20.1
      checks.inventory-generation-20-1 = mkEval "generation.20.1" (
        lib.hasInfix "duxSessionFile" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: generation.20.2
      checks.inventory-generation-20-2 = mkEval "generation.20.2" (
        lib.hasInfix "ojuny-dux-session.json" (builtins.readFile ../lib/mk-ojuny.nix)
      );

      # INVENTORY: wrapper.2.1
      checks.inventory-wrapper-2-1 = mkEval "wrapper.2.1" (
        !(builtins.tryEval (
          builtins.deepSeq
            (import ../lib/mk-dux-wrapper.nix {
              inherit lib pkgs;
              dux = pkgs.hello;
              quickshell = pkgs.quickshell.overrideAttrs (_: {
                version = "0.2.0";
              });
            }).drvPath
            true
        )).success
      );

      # INVENTORY: wrapper.4.1
      checks.inventory-wrapper-4-1 = pkgs.runCommand "check-inventory-wrapper-4-1" { } ''
        grep -q 'palette = 0=272e33' ${ghosttyConfig}
        grep -q 'palette = 15=fdf6e3' ${ghosttyConfig}
        touch $out
      '';

      # INVENTORY: wrapper.4.2
      checks.inventory-wrapper-4-2 = pkgs.runCommand "check-inventory-wrapper-4-2" { } ''
        grep -q 'background = 272e33' ${ghosttyConfig}
        grep -q 'foreground = d3c6aa' ${ghosttyConfig}
        grep -q 'selection-background = 414b50' ${ghosttyConfig}
        touch $out
      '';

      # INVENTORY: wrapper.4.3
      checks.inventory-wrapper-4-3 = pkgs.runCommand "check-inventory-wrapper-4-3" { } ''
        test "$(grep -c '^keybind = ' ${ghosttyConfig})" = 13
        touch $out
      '';

      # INVENTORY: wrapper.4.4
      checks.inventory-wrapper-4-4 = pkgs.runCommand "check-inventory-wrapper-4-4" { } ''
        test "$(tail -c 1 ${ghosttyConfig} | od -An -t x1 | tr -d ' ')" = 0a
        touch $out
      '';

      # INVENTORY: filemanager.1.1
      checks.inventory-filemanager-1-1 = mkEval "filemanager.1.1" (duxFile.package == pkgs.hello);

      # INVENTORY: filemanager.1.2
      checks.inventory-filemanager-1-2 = mkEval "filemanager.1.2" (nautilusFile.package == pkgs.nautilus);

      # INVENTORY: filemanager.1.3
      checks.inventory-filemanager-1-3 = mkEval "filemanager.1.3" (customFile.package == pkgs.hello);

      # INVENTORY: filemanager.1.4
      checks.inventory-filemanager-1-4 = mkEval "filemanager.1.4" (disabledFile.package == null);

      # INVENTORY: filemanager.2.1
      checks.inventory-filemanager-2-1 = mkEval "filemanager.2.1" (
        duxFile.desktopId == "dev.duxlabs.files.desktop"
      );

      # INVENTORY: filemanager.2.2
      checks.inventory-filemanager-2-2 = mkEval "filemanager.2.2" (
        nautilusFile.desktopId == "org.gnome.Nautilus.desktop"
      );

      # INVENTORY: filemanager.2.3
      checks.inventory-filemanager-2-3 = mkEval "filemanager.2.3" (
        customFile.desktopId == null && disabledFile.desktopId == null
      );

      # INVENTORY: filemanager.3.1
      checks.inventory-filemanager-3-1 = mkEval "filemanager.3.1" (duxFile.command == "dfiles open");

      # INVENTORY: filemanager.3.2
      checks.inventory-filemanager-3-2 = mkEval "filemanager.3.2" (
        nautilusFile.command == "nautilus --new-window"
      );

      # INVENTORY: filemanager.3.3
      checks.inventory-filemanager-3-3 = mkEval "filemanager.3.3" (customFile.command == "custom-open");

      # INVENTORY: filemanager.3.4
      checks.inventory-filemanager-3-4 = mkEval "filemanager.3.4" (disabledFile.command == "dfiles open");

      # INVENTORY: filemanager.4.1
      checks.inventory-filemanager-4-1 = mkEval "filemanager.4.1" (
        duxFile.portal == true && nautilusFile.portal == false
      );

      # INVENTORY: filemanager.4.2
      checks.inventory-filemanager-4-2 = mkEval "filemanager.4.2" (
        customFile.portal == false && disabledFile.portal == false
      );

      # INVENTORY: filemanager.5.1
      checks.inventory-filemanager-5-1 = mkEval "filemanager.5.1" (
        builtins.length fileManagerLib.mimeTypes == 23
      );

      # INVENTORY: filemanager.5.2
      checks.inventory-filemanager-5-2 = mkEval "filemanager.5.2" (
        builtins.all (v: v == [ "dev.duxlabs.files.desktop" ]) (
          builtins.attrValues duxFile.mimeApplications
        )
      );

      # INVENTORY: filemanager.5.3
      checks.inventory-filemanager-5-3 = mkEval "filemanager.5.3" (disabledFile.mimeApplications == { });

      # INVENTORY: snap.10.1
      checks.inventory-snap-10-1 = pkgs.runCommand "check-inventory-snap-10-1" { } ''
        grep -q 'OJUNY_SNAP_RANGE' ${hm.xdg.configFile."ojuny/snap.conf".source}
        grep -q 'OJUNY_SNAP_BOTTOM_INSET' ${hm.xdg.configFile."ojuny/snap.conf".source}
        touch $out
      '';

      # INVENTORY: snap.10.2
      checks.inventory-snap-10-2 = mkEval "snap.10.2" (
        lib.hasInfix "OJUNY_SNAP_BOTTOM_INSET" (builtins.readFile ../modules/home-manager/default.nix)
      );

      # INVENTORY: wallpaper.1.1
      checks.inventory-wallpaper-1-1 = mkEval "wallpaper.1.1" (
        builtins.attrNames wallpaperPresets == [
          "abstract"
          "city"
          "default"
          "floyd"
          "logo"
          "retro"
          "stripes"
          "waves"
        ]
      );

      # INVENTORY: wallpaper.1.2
      checks.inventory-wallpaper-1-2 = mkEval "wallpaper.1.2" (
        wallpaperPresets.default.label == "Default"
        && builtins.baseNameOf (toString wallpaperPresets.default.file) == "preset-default.png"
      );

      # INVENTORY: wallpaper.1.3
      checks.inventory-wallpaper-1-3 = mkEval "wallpaper.1.3" (
        builtins.all (
          preset:
          builtins.all (
            fill:
            builtins.match "[0-9a-f]{6}" fill.color != null
            && builtins.match "base[0-9A-F]{2}" fill.slot != null
          ) preset.fills
        ) (builtins.attrValues wallpaperPresets)
      );

      # INVENTORY: wallpaper.1.4
      checks.inventory-wallpaper-1-4 = mkEval "wallpaper.1.4" (
        builtins.all (preset: builtins.length preset.fills > 0) (builtins.attrValues wallpaperPresets)
      );

      # INVENTORY: wallpaper.2.1
      checks.inventory-wallpaper-2-1 = mkEval "wallpaper.2.1" (
        lib.hasPrefix "ojuny-recolored-image.png" recolorName.name
      );

      # INVENTORY: wallpaper.2.2
      checks.inventory-wallpaper-2-2 = mkEval "wallpaper.2.2" (
        recolorName.SOURCE_FILLS != "" && recolorName.TARGET_FILLS != ""
      );

      # INVENTORY: wallpaper.2.3
      checks.inventory-wallpaper-2-3 = mkEval "wallpaper.2.3" (
        builtins.any (p: lib.hasInfix "python3" p.name) recolorName.nativeBuildInputs
      );

      # INVENTORY: wallpaper.3.1
      checks.inventory-wallpaper-3-1 = mkEval "wallpaper.3.1" (
        lib.hasInfix "exact" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.2
      checks.inventory-wallpaper-3-2 = mkEval "wallpaper.3.2" (
        lib.hasInfix "amount" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.3
      checks.inventory-wallpaper-3-3 = mkEval "wallpaper.3.3" (
        lib.hasInfix "alpha" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.4
      checks.inventory-wallpaper-3-4 = mkEval "wallpaper.3.4" (
        lib.hasInfix "RGB" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.5
      checks.inventory-wallpaper-3-5 = mkEval "wallpaper.3.5" (
        lib.hasInfix "must have equal length" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.6
      checks.inventory-wallpaper-3-6 = mkEval "wallpaper.3.6" (
        lib.hasInfix "unique" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.3.7
      checks.inventory-wallpaper-3-7 = mkEval "wallpaper.3.7" (
        lib.hasInfix "matched exactly" (builtins.readFile ../lib/recolor-wallpaper.py)
      );

      # INVENTORY: wallpaper.4.1
      checks.inventory-wallpaper-4-1 = pkgs.runCommand "check-inventory-wallpaper-4-1" { } ''
        test -d ${wallpaperSet.set}/builtin
        test -d ${wallpaperSet.set}/user
        touch $out
      '';

      # INVENTORY: wallpaper.4.2
      checks.inventory-wallpaper-4-2 = pkgs.runCommand "check-inventory-wallpaper-4-2" { } ''
        test -f ${wallpaperSet.directory}/builtin/default.png
        test -f ${wallpaperSet.directory}/builtin/city.png
        touch $out
      '';

      # INVENTORY: wallpaper.4.3
      checks.inventory-wallpaper-4-3 = pkgs.runCommand "check-inventory-wallpaper-4-3" { } ''
        test -L ${wallpaperSet.set}/user/builtin
        touch $out
      '';

      # INVENTORY: wallpaper.5.1
      checks.inventory-wallpaper-5-1 = mkEval "wallpaper.5.1" (
        builtins.all (name: lib.hasSuffix "png" name || lib.hasSuffix "jpeg" name) (
          builtins.attrNames wallpaperSetUser.userWallpapers
        )
      );

      # INVENTORY: wallpaper.5.2
      checks.inventory-wallpaper-5-2 = mkEval "wallpaper.5.2" (
        wallpaperSetUser.userWallpapers ? "preset-default.png"
      );

      # INVENTORY: wallpaper.5.3
      checks.inventory-wallpaper-5-3 = mkEval "wallpaper.5.3" (
        builtins.attrNames wallpaperSetEmpty.userWallpapers == [ ]
      );

      # INVENTORY: wallpaper.5.4
      checks.inventory-wallpaper-5-4 = mkEval "wallpaper.5.4" (
        !(wallpaperSetUser.userWallpapers ? "LICENSE")
      );

      # INVENTORY: wallpaper.6.1
      checks.inventory-wallpaper-6-1 = mkEval "wallpaper.6.1" (
        wallpaperSetSelected.userWallpapers ? "preset-city.png"
      );

      # INVENTORY: wallpaper.6.2
      checks.inventory-wallpaper-6-2 = mkEval "wallpaper.6.2" (
        lib.hasSuffix "preset-city.png" wallpaperSetSelected.selected
      );

      # INVENTORY: wallpaper.6.3
      checks.inventory-wallpaper-6-3 = mkEval "wallpaper.6.3" (
        lib.hasInfix "sanitizeDerivationName" (builtins.readFile ../lib/mk-wallpaper-set.nix)
      );

      # INVENTORY: wallpaper.6.4
      checks.inventory-wallpaper-6-4 = mkEval "wallpaper.6.4" (
        lib.hasInfix "asPath" (builtins.readFile ../lib/mk-wallpaper-set.nix)
      );

      # INVENTORY: wallpaper.7.1
      checks.inventory-wallpaper-7-1 = mkEval "wallpaper.7.1" (
        lib.hasSuffix "preset-city.png" wallpaperSetSelected.selected
      );

      # INVENTORY: wallpaper.7.2
      checks.inventory-wallpaper-7-2 = mkEval "wallpaper.7.2" (
        lib.hasSuffix "default.png" wallpaperSet.selected
      );

      # INVENTORY: wallpaper.7.3
      checks.inventory-wallpaper-7-3 = mkEval "wallpaper.7.3" (
        (import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
          presets = {
            default = wallpaperPresets.default;
          };
          colors = stylixColors.everforestDarkHard;
          defaultPreset = "missing";
        }).default == ""
      );

      # INVENTORY: wallpaper.7.4
      checks.inventory-wallpaper-7-4 = mkEval "wallpaper.7.4" (
        lib.hasSuffix "default.png" wallpaperSet.default
      );

      # INVENTORY: wallpaper.8.1
      checks.inventory-wallpaper-8-1 = mkEval "wallpaper.8.1" (wallpaperSet.recursive == true);

      # INVENTORY: wallpaper.8.2
      checks.inventory-wallpaper-8-2 = mkEval "wallpaper.8.2" (
        (import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
          presets = { };
          cycleIncludeBuiltins = false;
        }).recursive == false
      );

      # INVENTORY: wallpaper.9.1
      checks.inventory-wallpaper-9-1 = mkEval "wallpaper.9.1" (
        wallpaperSet.presets.default.label == "Default"
        && lib.hasSuffix "default.png" wallpaperSet.presets.default.path
      );

      # INVENTORY: wallpaper.9.2
      checks.inventory-wallpaper-9-2 = mkEval "wallpaper.9.2" (
        (import ../lib/mk-wallpaper-set.nix { inherit lib pkgs; } {
          presets = {
            nolabel = lib.removeAttrs wallpaperPresets.default [ "label" ];
          };
          colors = stylixColors.everforestDarkHard;
        }).presets.nolabel.label == "nolabel"
      );

      # INVENTORY: wallpaper.9.3
      checks.inventory-wallpaper-9-3 = mkEval "wallpaper.9.3" (
        wallpaperSetUser.userWallpapers ? "preset-default.png"
      );

      # INVENTORY: wallpaper.10.1
      checks.inventory-wallpaper-10-1 = mkEval "wallpaper.10.1" (
        lib.hasPrefix "ojuny-stylix-wallpaper.png" legacyWallpaper.name
      );

      # INVENTORY: wallpaper.10.2
      checks.inventory-wallpaper-10-2 = mkEval "wallpaper.10.2" (
        legacyWallpaper.SOURCE_FILLS != "" && legacyWallpaper.TARGET_FILLS != ""
      );

      # INVENTORY: menu.1.2
      checks.inventory-menu-1-2 = mkEval "menu.1.2" (
        let
          m =
            menuLib.merge
              {
                a = {
                  icon = "a";
                  label = "A";
                };
              }
              {
                a = {
                  label = "B";
                };
              };
        in
        m.a.icon == "a" && m.a.label == "B"
      );

      # INVENTORY: menu.1.3
      checks.inventory-menu-1-3 = mkEval "menu.1.3" (
        let
          m =
            menuLib.merge
              {
                a = {
                  icon = "a";
                  label = "A";
                };
              }
              {
                "a.b" = {
                  icon = "b";
                  label = "B";
                };
              };
        in
        lib.hasInfix "\"a.b\"" (menuLib.toMenuJson m)
      );

      # INVENTORY: menu.2.1
      checks.inventory-menu-2-1 = mkEval "menu.2.1" (
        !(lib.hasInfix "null" (
          menuLib.toMenuJson {
            a = {
              icon = "a";
              label = "A";
              action = null;
            };
          }
        ))
      );

      # INVENTORY: menu.2.2
      checks.inventory-menu-2-2 = mkEval "menu.2.2" (
        !(lib.hasInfix "aliases" (
          menuLib.toMenuJson {
            a = {
              icon = "a";
              label = "A";
              aliases = [ ];
            };
          }
        ))
      );

      # INVENTORY: menu.2.3
      checks.inventory-menu-2-3 = mkEval "menu.2.3" (
        lib.hasInfix "\"checked\":false" (
          menuLib.toMenuJson {
            a = {
              icon = "a";
              label = "A";
              checked = false;
            };
          }
        )
        && lib.hasInfix "\"target\":\"\"" (
          menuLib.toMenuJson {
            a = {
              icon = "a";
              label = "A";
              target = "";
            };
          }
        )
      );

      # INVENTORY: menu.2.4
      checks.inventory-menu-2-4 = mkEval "menu.2.4" (
        menuLib.toMenuJson {
          a = {
            icon = null;
            label = null;
          };
        } == "{\"a\":{}}"
      );

      # INVENTORY: menu.3.1
      checks.inventory-menu-3-1 = mkEval "menu.3.1" (
        lib.hasInfix "menuPath" (builtins.readFile ../modules/nixos/default.nix)
      );

      # INVENTORY: menu.3.2
      checks.inventory-menu-3-2 = mkEval "menu.3.2" (
        lib.hasInfix "lib.mkDefault" (builtins.readFile ../modules/nixos/default.nix)
      );

      # INVENTORY: menu.3.3
      checks.inventory-menu-3-3 = mkEval "menu.3.3" (
        lib.hasInfix "menuTree" (builtins.readFile ../modules/nixos/default.nix)
      );

      # INVENTORY: theming.1.1
      checks.inventory-theming-1-1 = mkEval "theming.1.1" (
        let
          t = (stylixColors.dankTheme stylixColors.everforestDarkHard).dark;
        in
        t.primary == "#a7c080" && t.error == "#7fbbb3" && t.warning == "#dbbc7f" && t.info == "#e69875"
      );

      # INVENTORY: theming.1.2
      checks.inventory-theming-1-2 = mkEval "theming.1.2" (
        let
          t = (stylixColors.dankTheme stylixColors.everforestDarkHard).dark;
        in
        t.surface == "#2e383c" && t.surfaceVariant == "#414b50" && t.outline == "#859289"
      );

      # INVENTORY: theming.1.3
      checks.inventory-theming-1-3 = mkEval "theming.1.3" (
        (stylixColors.dankTheme stylixColors.everforestDarkHard).dark
        == (stylixColors.dankTheme stylixColors.everforestDarkHard).light
      );

      # INVENTORY: theming.1.4
      checks.inventory-theming-1-4 = mkEval "theming.1.4" (
        (stylixColors.dankTheme stylixColors.everforestDarkHard).dark.name == "Stylix"
      );

      # INVENTORY: theming.2.1
      checks.inventory-theming-2-1 = mkEval "theming.2.1" (
        stylixColors.everforestDarkHard.base00 == "272e33"
        && stylixColors.everforestDarkHard.base0F == "4c3743"
      );

      # INVENTORY: theming.2.2
      checks.inventory-theming-2-2 = mkEval "theming.2.2" (
        stylixColors.everforestDarkHard.withHashtag.base00 == "#272e33"
      );

      # INVENTORY: theming.2.3
      checks.inventory-theming-2-3 = mkEval "theming.2.3" (
        stylixColors.fallbackTheme.dark.name == "Everforest Dark Hard"
      );

      # INVENTORY: theming.3.1
      checks.inventory-theming-3-1 = mkEval "theming.3.1" (
        (stylixColors.mangoColors stylixColors.everforestDarkHard).border_color == "0x414b50ff"
      );

      # INVENTORY: theming.3.2
      checks.inventory-theming-3-2 = mkEval "theming.3.2" (
        (stylixColors.mangoColors stylixColors.everforestDarkHard).focus_color == "0xa7c080ff"
      );

      # INVENTORY: theming.3.3
      checks.inventory-theming-3-3 = mkEval "theming.3.3" (
        (stylixColors.mangoColors stylixColors.everforestDarkHard).root_color == "0x323232ff"
      );

      # INVENTORY: theming.3.4
      checks.inventory-theming-3-4 = mkEval "theming.3.4" (
        (stylixColors.mangoColors stylixColors.everforestDarkHard).drop_color == "0x414b5055"
      );

      # INVENTORY: runner.1.1
      checks.inventory-runner-1-1 = mkEval "runner.1.1" (runner.name == "ojuny-desktop");

      # INVENTORY: runner.7.6
      checks.inventory-runner-7-6 = mkEval "runner.7.6" (
        builtins.all (name: pluginSet.${name}.enable or false) [
          "dankMenu"
          "dankKDEConnect"
          "nixMonitor"
          "localServices"
          "scratchpadHelper"
          "developerUtilities"
        ]
      );

      # INVENTORY: winmenu.5.1
      checks.inventory-winmenu-5-1 = mkEval "winmenu.5.1" (lib.hasInfix "ojuny-WinMenu" winmenuSource);

      # INVENTORY: winmenu.5.2
      checks.inventory-winmenu-5-2 = mkEval "winmenu.5.2" (
        lib.hasInfix "coreutils" winmenuSource && lib.hasInfix "systemd" winmenuSource
      );

      # INVENTORY: scripts.3.1
      checks.inventory-scripts-3-1 = mkEval "scripts.3.1" (
        lib.hasInfix "evalModules" genOptionsSource && lib.hasInfix "ojuny-options.nix" genOptionsSource
      );

      # INVENTORY: scripts.3.2
      checks.inventory-scripts-3-2 = mkEval "scripts.3.2" (lib.hasInfix "internal" genOptionsSource);

      # INVENTORY: scripts.3.3
      checks.inventory-scripts-3-3 = mkEval "scripts.3.3" (lib.hasInfix "elemType" genOptionsSource);

      # INVENTORY: scripts.3.4
      checks.inventory-scripts-3-4 = mkEval "scripts.3.4" (lib.hasInfix "unknown" genOptionsSource);

      # INVENTORY: scripts.3.5
      checks.inventory-scripts-3-5 = mkEval "scripts.3.5" (lib.hasInfix "description" genOptionsSource);

      # INVENTORY: integration.1.1
      checks.inventory-integration-1-1 = mkEval "integration.1.1" (splash ? enable);

      # INVENTORY: integration.1.2
      checks.inventory-integration-1-2 = mkEval "integration.1.2" (
        lib.hasInfix "splash.tips" integrationSource
      );

      # INVENTORY: integration.1.3
      checks.inventory-integration-1-3 = mkEval "integration.1.3" (
        lib.hasInfix "targetFills" integrationSource
      );

      # INVENTORY: integration.1.4
      checks.inventory-integration-1-4 = mkEval "integration.1.4" (
        lib.hasInfix "useStylixTheme" integrationSource
      );

      # INVENTORY: integration.2.1
      checks.inventory-integration-2-1 = mkEval "integration.2.1" (
        lib.hasInfix "mango-session.target" integrationSource
      );

      # INVENTORY: integration.2.2
      checks.inventory-integration-2-2 = mkEval "integration.2.2" (
        lib.hasInfix "fadeIn" integrationSource && lib.hasInfix "fadeOut" integrationSource
      );

      # INVENTORY: integration.2.3
      checks.inventory-integration-2-3 = mkEval "integration.2.3" (
        lib.hasInfix "ojuny-login-splash" integrationSource
      );

      # INVENTORY: integration.2.4
      checks.inventory-integration-2-4 = mkEval "integration.2.4" (
        lib.hasInfix "showOnRebuild" integrationSource
      );

      # INVENTORY: integration.2.5
      checks.inventory-integration-2-5 = mkEval "integration.2.5" (
        lib.hasInfix "restartIfChanged" integrationSource
      );

      # INVENTORY: integration.3.1
      checks.inventory-integration-3-1 = mkEval "integration.3.1" (splashHm ? enable);

      # INVENTORY: integration.3.2
      checks.inventory-integration-3-2 = mkEval "integration.3.2" (
        lib.hasInfix "showOnRebuild" hmSource
        && lib.hasInfix "fadeIn" hmSource
        && lib.hasInfix "fadeOut" hmSource
      );
    };
}
