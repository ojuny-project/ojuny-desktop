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
        hm
        hmFor
        hmStylix
        hmOptions
        stylixColors
        duxDefaults
        ;

      menuRow = {
        icon = "science";
        label = "Fixture";
        action = "true";
      };

      disabled = hmFor [ ({ ... }: { desktop.ojuny.enable = lib.mkForce false; }) ];
      topCfg = hmFor [ ({ ... }: { desktop.ojuny.mango.snap.topInset = 60; }) ];
      osMenuCfg = hmFor [
        ({ ... }: {
          _module.args.osConfig = {
            desktop.ojuny.dankMenu = {
              enable = true;
              settings = { };
              menu."os.row" = menuRow;
              extraEntries."os.extra" = menuRow;
            };
          };
          desktop.ojuny.dankMenu.menu."local.row" = menuRow;
        })
      ];
      localMenuCfg = hmFor [
        ({ ... }: {
          desktop.ojuny.dankMenu.enable = true;
          desktop.ojuny.dankMenu.menu."local.row" = menuRow;
        })
      ];
      helloCfg = hmFor [ ({ ... }: { desktop.ojuny.defaultApps = [ pkgs.hello ]; }) ];
      noFileManager = hmFor [ ({ ... }: { desktop.ojuny.fileManager.enable = false; }) ];
      userBind = hmFor [
        ({ ... }: { desktop.ojuny.mango.binds.common.files.args = [ "fixture-open" ]; })
      ];
      statusCfg = hmFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "status"; }) ];
      noneCfg = hmFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "none"; }) ];
      customCfg = hmFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "custom"; }) ];
      globalCfg = hmFor [ ({ ... }: { desktop.ojuny.mango.global.border_width = 5; }) ];
      caelestiaCfg = hmFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "caelestia"; }) ];
      cityCfg = hmFor [ ({ ... }: { desktop.ojuny.wallpaper.preset = "city"; }) ];
      kdeOffCfg = hmFor [ ({ ... }: { services.kdeconnect.enable = false; }) ];
      mimeOffCfg = hmFor [ ({ ... }: { desktop.ojuny.fileManager.enable = false; }) ];
      mimeUserCfg = hmFor [
        ({ ... }: {
          xdg.mime.defaultApplications."inode/directory" = [ "fixture.desktop" ];
        })
      ];
      portalOffCfg = hmFor [
        ({ ... }: {
          desktop.ojuny.fileManager.package = "dux-files";
          desktop.ojuny.fileManager.portal = false;
        })
      ];
      nautilusCfg = hmFor [ ({ ... }: { desktop.ojuny.fileManager.package = "nautilus"; }) ];
      stylixMissingCfg = hmFor [ ({ ... }: { desktop.ojuny.stylix.enable = true; }) ];
      stylixMissingResult = common.hmResultFor [ ({ ... }: { desktop.ojuny.stylix.enable = true; }) ];
      stylixUserImage = hmFor [
        inputs.stylix.homeModules.stylix
        ({ ... }: {
          desktop.ojuny.stylix.enable = true;
          stylix.image = ../lib/wallpapers/preset-city.png;
        })
      ];
      sessionPkg = builtins.head (
        builtins.filter (p: lib.hasPrefix "ojuny-desktop-session-hm" (p.name or "")) hm.home.packages
      );
      hmSource = builtins.readFile ../modules/home-manager/default.nix;
    in
    {
      # INVENTORY: home.1.1
      checks.inventory-home-1-1 = mkEval "home.1.1" (
        builtins.all (name: hmOptions.desktop.ojuny ? ${name}) [
          "enable"
          "splash"
          "mango"
          "dux"
          "fileManager"
          "defaultApps"
          "dankMenu"
          "wallpaper"
          "stylix"
        ]
        && hmOptions.services ? ojuny-login-splash
      );

      # INVENTORY: home.1.2
      checks.inventory-home-1-2 = mkEval "home.1.2" (
        !(builtins.any (name: lib.hasPrefix "ojuny" name) (builtins.attrNames disabled.xdg.configFile))
        && !(builtins.any (p: lib.hasPrefix "ojuny" (p.name or "")) disabled.home.packages)
        && !(disabled.systemd.user.services ? ojuny-config)
      );

      # INVENTORY: home.2.1
      checks.inventory-home-2-1 = pkgs.runCommand "check-inventory-home-2-1" { } ''
        grep -q 'OJUNY_SNAP_RANGE=150' ${hm.xdg.configFile."ojuny/snap.conf".source}
        grep -q 'OJUNY_SNAP_BOTTOM_INSET=5' ${hm.xdg.configFile."ojuny/snap.conf".source}
        touch $out
      '';

      # INVENTORY: home.2.2
      checks.inventory-home-2-2 = pkgs.runCommand "check-inventory-home-2-2" { } ''
        grep -q 'OJUNY_SNAP_TOP_INSET=60' ${topCfg.xdg.configFile."ojuny/snap.conf".source}
        grep -q 'OJUNY_SNAP_RANGE=150' ${topCfg.xdg.configFile."ojuny/snap.conf".source}
        touch $out
      '';

      # INVENTORY: home.3.1
      checks.inventory-home-3-1 = pkgs.runCommand "check-inventory-home-3-1" { } ''
        grep -q '"os.row"' ${osMenuCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath}
        touch $out
      '';

      # INVENTORY: home.3.2
      checks.inventory-home-3-2 = pkgs.runCommand "check-inventory-home-3-2" { } ''
        grep -q '"local.row"' ${localMenuCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath}
        touch $out
      '';

      # INVENTORY: home.3.3
      checks.inventory-home-3-3 = pkgs.runCommand "check-inventory-home-3-3" { } ''
        grep -q '"os.extra"' ${osMenuCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath}
        touch $out
      '';

      # INVENTORY: home.4.1
      checks.inventory-home-4-1 = mkEval "home.4.1" (
        let
          names = map (p: p.name) hm.desktop.ojuny.defaultApps;
        in
        builtins.all (prefix: builtins.any (name: lib.hasPrefix prefix name) names) [
          "ghostty"
          "firefox"
          "dgop"
          "dsearch"
          "dankcalendar"
          "ojuny-WinMenu"
        ]
      );

      # INVENTORY: home.4.2
      checks.inventory-home-4-2 = mkEval "home.4.2" (
        let
          names = map (p: p.name) helloCfg.desktop.ojuny.defaultApps;
        in
        builtins.length names == 1 && lib.hasPrefix "hello" (builtins.head names)
      );

      # INVENTORY: home.4.3
      checks.inventory-home-4-3 = mkEval "home.4.3" (
        builtins.any (name: lib.hasInfix "dux-files" name) (map (p: p.name) hm.home.packages)
        && !(builtins.any (name: lib.hasInfix "dux-files" name) (
          map (p: p.name) noFileManager.home.packages
        ))
      );

      # INVENTORY: home.5.1
      checks.inventory-home-5-1 = mkEval "home.5.1" (
        hm.desktop.ojuny.mango.binds.common.files.args == "dfiles open"
      );

      # INVENTORY: home.5.2
      checks.inventory-home-5-2 = mkEval "home.5.2" (
        userBind.desktop.ojuny.mango.binds.common.files.args == [ "fixture-open" ]
      );

      # INVENTORY: home.6.1
      checks.inventory-home-6-1 = mkEval "home.6.1" (
        builtins.filter (
          name:
          statusCfg.desktop.ojuny.dux.barConfigs.${name}.enabled
          && statusCfg.desktop.ojuny.dux.barConfigs.${name}.visible
        ) (builtins.attrNames statusCfg.desktop.ojuny.dux.barConfigs) == [ "status" ]
      );

      # INVENTORY: home.6.2
      checks.inventory-home-6-2 = mkEval "home.6.2" (
        builtins.filter (
          name:
          noneCfg.desktop.ojuny.dux.barConfigs.${name}.enabled
          || noneCfg.desktop.ojuny.dux.barConfigs.${name}.visible
        ) (builtins.attrNames noneCfg.desktop.ojuny.dux.barConfigs) == [ ]
      );

      # INVENTORY: home.6.3
      checks.inventory-home-6-3 = mkEval "home.6.3" (
        let
          bar = customCfg.desktop.ojuny.dux.barConfigs.custom;
        in
        bar.enabled && bar.visible && bar.name == "Custom bar" && bar._order == 10
      );

      # INVENTORY: home.7.1
      checks.inventory-home-7-1 =
        let
          cmds = hm.desktop.ojuny.mango.execOnce;
          n = builtins.length cmds;
        in
        mkEval "home.7.1" (
          builtins.match ".*dbus-update-activation-environment.*" (builtins.elemAt cmds (n - 3)) != null
          && builtins.elemAt cmds (n - 2) == "systemctl --user reset-failed"
          && builtins.elemAt cmds (n - 1) == "systemctl --user start mango-session.target"
        );

      # INVENTORY: home.8.1
      checks.inventory-home-8-1 = mkEval "home.8.1" (
        hm.systemd.user.targets.mango-session.Unit.BindsTo == [ "graphical-session.target" ]
        && builtins.all (name: builtins.elem name hm.systemd.user.targets.mango-session.Unit.Wants) [
          "graphical-session-pre.target"
          "xdg-desktop-autostart.target"
        ]
      );

      # INVENTORY: home.8.2
      checks.inventory-home-8-2 = mkEval "home.8.2" (
        hm.systemd.user.targets.mango-session.Unit.After == [ "graphical-session-pre.target" ]
        && hm.systemd.user.targets.mango-session.Unit.Before == [ "xdg-desktop-autostart.target" ]
      );

      # INVENTORY: home.10.1
      checks.inventory-home-10-1 = mkEval "home.10.1" (
        hm.desktop.ojuny.mango.global ? focus_color && hmStylix.desktop.ojuny.mango.global ? focus_color
      );

      # INVENTORY: home.10.2
      checks.inventory-home-10-2 = mkEval "home.10.2" (
        globalCfg.desktop.ojuny.mango.global.border_width == 5
        && builtins.isAttrs globalCfg.desktop.ojuny.mango.global
      );

      # INVENTORY: home.11.1
      checks.inventory-home-11-1 = mkEval "home.11.1" (
        hm.desktop.ojuny.dux.settings.frameEnabled == false
        && caelestiaCfg.desktop.ojuny.dux.settings.frameEnabled == true
      );

      # INVENTORY: home.11.2
      checks.inventory-home-11-2 = mkEval "home.11.2" (
        hmStylix.desktop.ojuny.stylix.enable == true
        && lib.hasInfix "ojuny-dux-stylix-theme.json" hmSource
        && lib.hasInfix "monoFontFamily" hmSource
        && lib.hasInfix "popupTransparency" hmSource
      );

      # INVENTORY: home.11.3
      checks.inventory-home-11-3 = mkEval "home.11.3" (
        lib.hasInfix "ojuny-dux-everforest-theme.json" hmSource
      );

      # INVENTORY: home.11.4
      checks.inventory-home-11-4 = mkEval "home.11.4" (
        lib.hasSuffix "city.png" cityCfg.desktop.ojuny.wallpaper.selected
        && lib.hasInfix "lockScreenWallpaperPath" hmSource
      );

      # INVENTORY: home.12.1
      checks.inventory-home-12-1 = mkEval "home.12.1" (
        cityCfg.desktop.ojuny.dux.session.configVersion == 7
        && cityCfg.desktop.ojuny.dux.session.wallpaperPath == cityCfg.desktop.ojuny.wallpaper.selected
      );

      # INVENTORY: home.12.2
      checks.inventory-home-12-2 = mkEval "home.12.2" (
        builtins.all (name: hm.desktop.ojuny.dux.session ? ${name}) [
          "wallpaperPathLight"
          "wallpaperPathDark"
          "wallpaperCyclingFolderPath"
          "wallpaperCyclingRecursive"
        ]
      );

      # INVENTORY: home.13.1
      checks.inventory-home-13-1 = mkEval "home.13.1" (
        builtins.all (name: hm.desktop.ojuny.wallpaper ? ${name}) [
          "default"
          "directory"
          "presets"
          "selected"
          "set"
          "userWallpapers"
        ]
      );

      # INVENTORY: home.14.1
      checks.inventory-home-14-1 = mkEval "home.14.1" (
        let
          names = map (p: p.name) hm.home.packages;
        in
        builtins.any (name: lib.hasPrefix "ojuny-mango" name) names
        && builtins.any (name: lib.hasPrefix "ojuny-snap" name) names
        && builtins.any (name: lib.hasPrefix "ojuny-desktop-session-hm" name) names
      );

      # INVENTORY: home.14.2
      checks.inventory-home-14-2 = mkEval "home.14.2" (
        let
          names = map (p: p.name) helloCfg.home.packages;
        in
        builtins.any (name: lib.hasPrefix "hello" name) names
        && builtins.any (name: lib.hasInfix "dux-files" name) names
      );

      # INVENTORY: home.15.1
      checks.inventory-home-15-1 = mkEval "home.15.1" (
        hm.services.kdeconnect.enable == true && kdeOffCfg.services.kdeconnect.enable == false
      );

      # INVENTORY: home.16.1
      checks.inventory-home-16-1 = mkEval "home.16.1" (
        builtins.all (name: hm.xdg.configFile ? ${name}) [
          "mango/ojuny.toml"
          "dms/config.d/00-ojuny.json"
          "dms/cheatsheets/binds.json"
        ]
      );

      # INVENTORY: home.16.2
      checks.inventory-home-16-2 = mkEval "home.16.2" (
        hm.xdg.configFile."ojuny/snap.conf".source == hm.xdg.configFile."ojuny/snap.conf".source
        && hm.xdg.configFile ? "ojuny/snap.conf"
      );

      # INVENTORY: home.16.3
      checks.inventory-home-16-3 = mkEval "home.16.3" (
        let
          text = hm.xdg.configFile."systemd/user/graphical-session.target.d/10-ojuny.conf".text;
        in
        lib.hasInfix "StopWhenUnneeded=false" text && lib.hasInfix "RefuseManualStart=false" text
      );

      # INVENTORY: home.16.4
      checks.inventory-home-16-4 = mkEval "home.16.4" (
        builtins.all
          (
            name:
            let
              text = hm.xdg.configFile.${name}.text;
            in
            lib.hasInfix "X-RestartIfChanged=false" text && lib.hasInfix "X-StopIfChanged=false" text
          )
          [
            "systemd/user/xdg-desktop-portal.service.d/10-ojuny.conf"
            "systemd/user/xdg-desktop-portal-gtk.service.d/10-ojuny.conf"
            "systemd/user/xdg-desktop-portal-wlr.service.d/10-ojuny.conf"
          ]
      );

      # INVENTORY: home.16.5
      checks.inventory-home-16-5 = mkEval "home.16.5" (
        lib.hasInfix "RefuseManualStart=false"
          hm.xdg.configFile."systemd/user/graphical-session.target.d/10-ojuny.conf".text
      );

      # INVENTORY: home.17.1
      checks.inventory-home-17-1 = mkEval "home.17.1" (
        lib.hasInfix "install -d -m 0755" hm.home.activation.ojunyDuxFirstLaunch.data
        && lib.hasInfix "dms" hm.home.activation.ojunyDuxFirstLaunch.data
      );

      # INVENTORY: home.17.2
      checks.inventory-home-17-2 = mkEval "home.17.2" (
        lib.hasInfix ".firstlaunch" hm.home.activation.ojunyDuxFirstLaunch.data
        && lib.hasInfix "touch" hm.home.activation.ojunyDuxFirstLaunch.data
      );

      # INVENTORY: home.17.3
      checks.inventory-home-17-3 = mkEval "home.17.3" (
        lib.hasInfix "$DRY_RUN_CMD" hm.home.activation.ojunyDuxFirstLaunch.data
      );

      # INVENTORY: home.18.1
      checks.inventory-home-18-1 = mkEval "home.18.1" (mimeOffCfg.xdg.mime.defaultApplications == { });

      # INVENTORY: home.18.2
      checks.inventory-home-18-2 = mkEval "home.18.2" (
        mimeUserCfg.xdg.mime.defaultApplications."inode/directory" == [ "fixture.desktop" ]
      );

      # INVENTORY: home.19.1
      checks.inventory-home-19-1 = mkEval "home.19.1" (
        let
          names = map (p: p.name) hm.xdg.portal.extraPortals;
        in
        builtins.any (name: lib.hasInfix "dux-files" name) names
        && !(builtins.any (name: lib.hasInfix "dux-files" name) (
          map (p: p.name) portalOffCfg.xdg.portal.extraPortals
        ))
      );

      # INVENTORY: home.19.2
      checks.inventory-home-19-2 = mkEval "home.19.2" (
        hm.xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" == "dfiles"
        && !(portalOffCfg.xdg.portal.config ? common)
      );

      # INVENTORY: home.20.1
      checks.inventory-home-20-1 = mkEval "home.20.1" (
        hm.systemd.user.services ? dfiles
        && !(noFileManager.systemd.user.services ? dfiles)
        && !(nautilusCfg.systemd.user.services ? dfiles)
      );

      # INVENTORY: home.20.2
      checks.inventory-home-20-2 = mkEval "home.20.2" (
        hm.systemd.user.services.dfiles.Unit."X-SwitchMethod" == "keep-old"
        && hm.systemd.user.services.dfiles.Service.Restart == "on-failure"
        && hm.systemd.user.services.dfiles.Service.RestartSec == 2
      );

      # INVENTORY: home.20.3
      checks.inventory-home-20-3 = mkEval "home.20.3" (
        lib.hasSuffix "dfiles run --session --hidden --keep-running" (
          builtins.head hm.systemd.user.services.dfiles.Service.ExecStart
        )
      );

      # INVENTORY: home.21.1
      checks.inventory-home-21-1 = mkEval "home.21.1" (
        hm.systemd.user.services.ojuny-config.Service.Type == "oneshot"
        && hm.systemd.user.services.ojuny-config.Install.WantedBy == [ "basic.target" ]
      );

      # INVENTORY: home.21.2
      checks.inventory-home-21-2 = mkEval "home.21.2" (
        hm.systemd.user.services.ojuny-config.Service.RemainAfterExit == true
        && lib.hasInfix "--seed" (builtins.head hm.systemd.user.services.ojuny-config.Service.ExecStart)
      );

      # INVENTORY: home.22.1
      checks.inventory-home-22-1 = mkEval "home.22.1" (
        !(builtins.tryEval (builtins.deepSeq stylixMissingResult.activationPackage true)).success
      );

      # INVENTORY: home.22.2
      checks.inventory-home-22-2 = mkEval "home.22.2" (
        common.hmStylixResult.activationPackage.drvPath != ""
      );

      # INVENTORY: home.23.1
      checks.inventory-home-23-1 = mkEval "home.23.1" (
        hmStylix.stylix.image == hmStylix.desktop.ojuny.wallpaper.selected
      );

      # INVENTORY: home.23.2
      checks.inventory-home-23-2 = mkEval "home.23.2" (
        lib.hasSuffix "-preset-city.png" stylixUserImage.stylix.image
      );

      # INVENTORY: home.24.1
      checks.inventory-home-24-1 = pkgs.runCommand "check-inventory-home-24-1" { } ''
        exec_path=$(sed -n 's/^Exec=//p' ${sessionPkg}/share/wayland-sessions/ojuny.desktop)
        grep -q 'hm-session-vars.sh' "$exec_path"
        touch $out
      '';

      # INVENTORY: home.24.2
      checks.inventory-home-24-2 = pkgs.runCommand "check-inventory-home-24-2" { } ''
        grep -q '^Exec=.*/bin/ojuny-hm-session' ${sessionPkg}/share/wayland-sessions/ojuny.desktop
        grep -q '^TryExec=.*/bin/ojuny-hm-session' ${sessionPkg}/share/wayland-sessions/ojuny.desktop
        touch $out
      '';

      # INVENTORY: home.24.3
      checks.inventory-home-24-3 = pkgs.runCommand "check-inventory-home-24-3" { } ''
        grep -q '^DesktopNames=mango;wlroots' ${sessionPkg}/share/wayland-sessions/ojuny.desktop
        touch $out
      '';

      # INVENTORY: home.24.4
      checks.inventory-home-24-4 = pkgs.runCommand "check-inventory-home-24-4" { } ''
        exec_path=$(sed -n 's/^Exec=//p' ${sessionPkg}/share/wayland-sessions/ojuny.desktop)
        grep -q 'ojuny-mango "\$@"' "$exec_path"
        touch $out
      '';

      # INVENTORY: home.24.5
      checks.inventory-home-24-5 = pkgs.runCommand "check-inventory-home-24-5" { } ''
        exec_path=$(sed -n 's/^TryExec=//p' ${sessionPkg}/share/wayland-sessions/ojuny.desktop)
        test -x "$exec_path"
        touch $out
      '';
    };
}
