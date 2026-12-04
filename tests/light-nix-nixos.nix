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
        nixos
        nixosFor
        nixosStylix
        stylixColors
        mangoDefaults
        barPresets
        ;

      cfg = nixos;
      cfgStylix = nixosStylix;
      disabled = nixosFor [ ({ ... }: { desktop.ojuny.enable = lib.mkForce false; }) ];

      menuRow = {
        icon = "science";
        label = "Fixture";
        action = "true";
      };

      menuCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.dankMenu.enable = true;
          desktop.ojuny.dankMenu.menu."fixture.row" = menuRow;
        })
      ];

      menuExtraCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.dankMenu.enable = true;
          desktop.ojuny.dankMenu.extraEntries."fixture.extra" = menuRow;
        })
      ];

      menuEmptyCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.dankMenu.enable = true;
        })
      ];

      menuSettingsCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.dankMenu.enable = true;
          desktop.ojuny.dankMenu.settings.fixtureKey = "keep";
          desktop.ojuny.dankMenu.menu."fixture.row" = menuRow;
        })
      ];

      helloCfg = nixosFor [ ({ ... }: { desktop.ojuny.defaultApps = [ pkgs.hello ]; }) ];
      noFileManager = nixosFor [ ({ ... }: { desktop.ojuny.fileManager.enable = false; }) ];
      userBind = nixosFor [
        ({ ... }: {
          desktop.ojuny.mango.binds.common.files.args = [ "fixture-open" ];
        })
      ];

      statusCfg = nixosFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "status"; }) ];
      noneCfg = nixosFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "none"; }) ];
      customCfg = nixosFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "custom"; }) ];

      rangeCfg = nixosFor [ ({ ... }: { desktop.ojuny.mango.snap.range = 300; }) ];
      globalCfg = nixosFor [ ({ ... }: { desktop.ojuny.mango.global.border_width = 5; }) ];
      caelestiaCfg = nixosFor [ ({ ... }: { desktop.ojuny.dux.barPreset = "caelestia"; }) ];
      cityCfg = nixosFor [ ({ ... }: { desktop.ojuny.wallpaper.preset = "city"; }) ];
      sessionNineCfg = nixosFor [ ({ ... }: { desktop.ojuny.dux.session.configVersion = 9; }) ];
      sessionEmptyCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.dux.session = lib.mkForce { };
        })
      ];
      nautilusCfg = nixosFor [ ({ ... }: { desktop.ojuny.fileManager.package = "nautilus"; }) ];
      mimeUserCfg = nixosFor [
        ({ ... }: {
          xdg.mime.defaultApplications."inode/directory" = "fixture.desktop";
        })
      ];
      portalOffCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.fileManager.package = "dux-files";
          desktop.ojuny.fileManager.portal = false;
        })
      ];
      nautilusFilesCfg = nixosFor [
        ({ ... }: {
          desktop.ojuny.fileManager.package = "nautilus";
        })
      ];
      kdeOffCfg = nixosFor [ ({ ... }: { programs.kdeconnect.enable = false; }) ];
      stylixMissingCfg = nixosFor [ ({ ... }: { desktop.ojuny.stylix.enable = true; }) ];
      stylixUserImage = nixosFor [
        inputs.stylix.nixosModules.stylix
        ({ ... }: {
          desktop.ojuny.stylix.enable = true;
          stylix.image = ../lib/wallpapers/preset-city.png;
        })
      ];

      sessionPkg = builtins.head cfg.services.displayManager.sessionPackages;

      snapCheck =
        target: expected:
        pkgs.runCommand "check-inventory-${common.dash target}" { } ''
          grep -q ${lib.escapeShellArg expected} ${cfg.environment.etc."ojuny/snap.conf".source}
          touch $out
        '';
    in
    {
      # INVENTORY: nixos.1.1
      checks.inventory-nixos-1-1 = mkEval "nixos.1.1" (
        builtins.all (name: common.nixosOptions.desktop.ojuny ? ${name}) [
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
      );

      # INVENTORY: nixos.1.2
      checks.inventory-nixos-1-2 = mkEval "nixos.1.2" (
        !(builtins.any (p: lib.hasInfix "ojuny" (p.name or "")) disabled.environment.systemPackages)
        && !(disabled.systemd.user.services ? ojuny-config)
        && !(disabled.environment.etc ? "ojuny/snap.conf")
      );

      # INVENTORY: nixos.1.3
      checks.inventory-nixos-1-3 =
        let
          renamed = nixosFor [ ({ ... }: { desktop.ojuny.dms.settings = { }; }) ];
        in
        mkEval "nixos.1.3" (renamed.desktop.ojuny.dux.settings ? animationDuration);

      # INVENTORY: nixos.2.1
      checks.inventory-nixos-2-1 = snapCheck "nixos.2.1" "OJUNY_SNAP_RANGE=150";

      # INVENTORY: nixos.2.2
      checks.inventory-nixos-2-2 = pkgs.runCommand "check-inventory-nixos-2-2" { } ''
        grep -q 'OJUNY_SNAP_RANGE=300' ${rangeCfg.environment.etc."ojuny/snap.conf".source}
        grep -q 'OJUNY_SNAP_GAP=4' ${rangeCfg.environment.etc."ojuny/snap.conf".source}
        touch $out
      '';

      # INVENTORY: nixos.2.3
      checks.inventory-nixos-2-3 = pkgs.runCommand "check-inventory-nixos-2-3" { } ''
        grep -n 'OJUNY_SNAP_RANGE' ${cfg.environment.etc."ojuny/snap.conf".source} > range
        grep -n 'OJUNY_SNAP_GAP' ${cfg.environment.etc."ojuny/snap.conf".source} > gap
        grep -n 'OJUNY_SNAP_LEFT_INSET' ${cfg.environment.etc."ojuny/snap.conf".source} > left
        grep -n 'OJUNY_SNAP_RIGHT_INSET' ${cfg.environment.etc."ojuny/snap.conf".source} > right
        grep -n 'OJUNY_SNAP_TOP_INSET' ${cfg.environment.etc."ojuny/snap.conf".source} > top
        grep -n 'OJUNY_SNAP_BOTTOM_INSET' ${cfg.environment.etc."ojuny/snap.conf".source} > bottom
        sort -n range gap left right top bottom | cut -d: -f2 | cut -d= -f1 > order
        printf '%s\n' OJUNY_SNAP_RANGE OJUNY_SNAP_GAP OJUNY_SNAP_LEFT_INSET OJUNY_SNAP_RIGHT_INSET OJUNY_SNAP_TOP_INSET OJUNY_SNAP_BOTTOM_INSET > expected
        diff -u expected order
        touch $out
      '';

      # INVENTORY: nixos.3.1
      checks.inventory-nixos-3-1 = mkEval "nixos.3.1" (
        lib.hasSuffix "-ojuny-dankmenu.json" menuCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath
      );

      # INVENTORY: nixos.3.2
      checks.inventory-nixos-3-2 = mkEval "nixos.3.2" (
        !(menuEmptyCfg.desktop.ojuny.dux.plugins.dankMenu.settings ? menuPath)
        && (menuExtraCfg.desktop.ojuny.dux.plugins.dankMenu.settings ? menuPath)
      );

      # INVENTORY: nixos.3.3
      checks.inventory-nixos-3-3 = pkgs.runCommand "check-inventory-nixos-3-3" { } ''
        grep -q '"fixture.extra"' ${menuExtraCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath}
        grep -q '"Fixture"' ${menuExtraCfg.desktop.ojuny.dux.plugins.dankMenu.settings.menuPath}
        touch $out
      '';

      # INVENTORY: nixos.3.4
      checks.inventory-nixos-3-4 = mkEval "nixos.3.4" (
        menuSettingsCfg.desktop.ojuny.dux.plugins.dankMenu.settings.fixtureKey == "keep"
        && menuSettingsCfg.desktop.ojuny.dux.plugins.dankMenu.settings ? menuPath
      );

      # INVENTORY: nixos.4.1
      checks.inventory-nixos-4-1 = mkEval "nixos.4.1" (
        let
          names = map (p: p.name) cfg.desktop.ojuny.defaultApps;
        in
        builtins.all (prefix: builtins.any (name: lib.hasPrefix prefix name) names) [
          "ghostty"
          "firefox"
          "dgop"
          "dsearch"
          "dankcalendar"
          "ojuny-WinMenu"
          "dux-files"
        ]
      );

      # INVENTORY: nixos.4.2
      checks.inventory-nixos-4-2 = mkEval "nixos.4.2" (
        lib.hasPrefix "hello" (builtins.head (map (p: p.name) helloCfg.desktop.ojuny.defaultApps))
      );

      # INVENTORY: nixos.4.3
      checks.inventory-nixos-4-3 = mkEval "nixos.4.3" (
        !(builtins.any (p: lib.hasInfix "dux-files" (p.name or "")) noFileManager.desktop.ojuny.defaultApps)
      );

      # INVENTORY: nixos.5.1
      checks.inventory-nixos-5-1 = mkEval "nixos.5.1" (
        cfg.desktop.ojuny.mango.binds.common.files.args == "dfiles open"
      );

      # INVENTORY: nixos.5.2
      checks.inventory-nixos-5-2 = mkEval "nixos.5.2" (
        userBind.desktop.ojuny.mango.binds.common.files.args == [ "fixture-open" ]
      );

      # INVENTORY: nixos.6.1
      checks.inventory-nixos-6-1 = mkEval "nixos.6.1" (
        builtins.filter (
          name:
          statusCfg.desktop.ojuny.dux.barConfigs.${name}.enabled
          && statusCfg.desktop.ojuny.dux.barConfigs.${name}.visible
        ) (builtins.attrNames statusCfg.desktop.ojuny.dux.barConfigs) == [ "status" ]
      );

      # INVENTORY: nixos.6.2
      checks.inventory-nixos-6-2 = mkEval "nixos.6.2" (
        builtins.filter (
          name:
          noneCfg.desktop.ojuny.dux.barConfigs.${name}.enabled
          || noneCfg.desktop.ojuny.dux.barConfigs.${name}.visible
        ) (builtins.attrNames noneCfg.desktop.ojuny.dux.barConfigs) == [ ]
      );

      # INVENTORY: nixos.6.3
      checks.inventory-nixos-6-3 = mkEval "nixos.6.3" (
        let
          bar = customCfg.desktop.ojuny.dux.barConfigs.custom;
        in
        bar.enabled && bar.visible && bar.name == "Custom bar" && bar._order == 10
      );

      # INVENTORY: nixos.6.4
      checks.inventory-nixos-6-4 = mkEval "nixos.6.4" (
        lib.removeAttrs cfg.desktop.ojuny.dux.barConfigs.default [
          "enabled"
          "visible"
        ] == lib.removeAttrs barPresets.presets.default [
          "enabled"
          "visible"
        ]
      );

      # INVENTORY: nixos.7.1
      checks.inventory-nixos-7-1 =
        let
          cmds = cfg.desktop.ojuny.mango.execOnce;
          n = builtins.length cmds;
        in
        mkEval "nixos.7.1" (
          builtins.match ".*dbus-update-activation-environment.*" (builtins.elemAt cmds (n - 3)) != null
          && builtins.elemAt cmds (n - 2) == "systemctl --user reset-failed"
          && builtins.elemAt cmds (n - 1) == "systemctl --user start mango-session.target"
        );

      # INVENTORY: nixos.7.2
      checks.inventory-nixos-7-2 =
        let
          cmds = cfg.desktop.ojuny.mango.execOnce;
          n = builtins.length cmds;
        in
        mkEval "nixos.7.2" (
          builtins.match ".*dbus-update-activation-environment.*" (builtins.elemAt cmds (n - 3)) != null
          && builtins.elemAt cmds (n - 1) == "systemctl --user start mango-session.target"
        );

      # INVENTORY: nixos.8.1
      checks.inventory-nixos-8-1 = mkEval "nixos.8.1" (
        cfg.systemd.user.targets.mango-session.bindsTo == [ "graphical-session.target" ]
      );

      # INVENTORY: nixos.8.2
      checks.inventory-nixos-8-2 = mkEval "nixos.8.2" (
        builtins.all (name: builtins.elem name cfg.systemd.user.targets.mango-session.wants) [
          "graphical-session-pre.target"
          "xdg-desktop-autostart.target"
        ]
      );

      # INVENTORY: nixos.8.3
      checks.inventory-nixos-8-3 = mkEval "nixos.8.3" (
        cfg.systemd.user.targets.mango-session.after == [ "graphical-session-pre.target" ]
        && cfg.systemd.user.targets.mango-session.before == [ "xdg-desktop-autostart.target" ]
      );

      # INVENTORY: nixos.11.1
      checks.inventory-nixos-11-1 = mkEval "nixos.11.1" (
        cfg.systemd.user.targets.graphical-session.unitConfig.StopWhenUnneeded == false
      );

      # INVENTORY: nixos.11.2
      checks.inventory-nixos-11-2 = mkEval "nixos.11.2" (
        cfg.systemd.user.targets.graphical-session.unitConfig.RefuseManualStart == false
      );

      # INVENTORY: nixos.12.1
      checks.inventory-nixos-12-1 = mkEval "nixos.12.1" (
        builtins.all (name: cfg.systemd.user.services.${name}.stopIfChanged == false) [
          "xdg-desktop-portal"
          "xdg-desktop-portal-gtk"
          "xdg-desktop-portal-wlr"
        ]
      );

      # INVENTORY: nixos.12.2
      checks.inventory-nixos-12-2 = mkEval "nixos.12.2" (
        builtins.all (name: cfg.systemd.user.services.${name}.restartIfChanged == false) [
          "xdg-desktop-portal"
          "xdg-desktop-portal-gtk"
          "xdg-desktop-portal-wlr"
        ]
      );

      # INVENTORY: nixos.13.1
      checks.inventory-nixos-13-1 = mkEval "nixos.13.1" (
        globalCfg.desktop.ojuny.mango.global.border_width == 5
        && globalCfg.desktop.ojuny.mango.global ? gap_inner_horizontal
      );

      # INVENTORY: nixos.13.2
      checks.inventory-nixos-13-2 = mkEval "nixos.13.2" (
        cfgStylix.desktop.ojuny.mango.global.focus_color
        == (stylixColors.mangoColors cfgStylix.lib.stylix.colors).focus_color
      );

      # INVENTORY: nixos.13.3
      checks.inventory-nixos-13-3 = mkEval "nixos.13.3" (
        cfg.desktop.ojuny.mango.global.focus_color
        == (stylixColors.mangoColors stylixColors.everforestDarkHard).focus_color
      );

      # INVENTORY: nixos.14.1
      checks.inventory-nixos-14-1 = mkEval "nixos.14.1" (
        cfg.desktop.ojuny.dux.settings.frameEnabled == false
        && caelestiaCfg.desktop.ojuny.dux.settings.frameEnabled == true
      );

      # INVENTORY: nixos.14.2
      checks.inventory-nixos-14-2 = mkEval "nixos.14.2" (
        cfgStylix.desktop.ojuny.dux.settings.currentThemeName == "custom"
        && lib.hasSuffix "-ojuny-dux-stylix-theme.json" cfgStylix.desktop.ojuny.dux.settings.customThemeFile
      );

      # INVENTORY: nixos.14.3
      checks.inventory-nixos-14-3 = mkEval "nixos.14.3" (
        cfgStylix.desktop.ojuny.dux.settings.fontFamily == cfgStylix.stylix.fonts.sansSerif.name
        && cfgStylix.desktop.ojuny.dux.settings.monoFontFamily == cfgStylix.stylix.fonts.monospace.name
        && cfgStylix.desktop.ojuny.dux.settings.popupTransparency == cfgStylix.stylix.opacity.popups
      );

      # INVENTORY: nixos.14.4
      checks.inventory-nixos-14-4 = mkEval "nixos.14.4" (
        lib.hasSuffix "-ojuny-dux-everforest-theme.json" cfg.desktop.ojuny.dux.settings.customThemeFile
      );

      # INVENTORY: nixos.14.5
      checks.inventory-nixos-14-5 = mkEval "nixos.14.5" (
        cityCfg.desktop.ojuny.dux.settings.lockScreenWallpaperPath
        == cityCfg.desktop.ojuny.wallpaper.selected
      );

      # INVENTORY: nixos.15.1
      checks.inventory-nixos-15-1 = mkEval "nixos.15.1" (
        cityCfg.desktop.ojuny.dux.session.configVersion == 7
        && cityCfg.desktop.ojuny.dux.session.wallpaperPath == cityCfg.desktop.ojuny.wallpaper.selected
      );

      # INVENTORY: nixos.15.2
      checks.inventory-nixos-15-2 = mkEval "nixos.15.2" (
        builtins.all (name: cfg.desktop.ojuny.dux.session ? ${name}) [
          "wallpaperPathLight"
          "wallpaperPathDark"
          "wallpaperCyclingFolderPath"
          "wallpaperCyclingRecursive"
        ]
      );

      # INVENTORY: nixos.15.3
      checks.inventory-nixos-15-3 = mkEval "nixos.15.3" (
        sessionNineCfg.desktop.ojuny.dux.session.configVersion == 9
        && sessionNineCfg.desktop.ojuny.dux.session ? wallpaperPath
      );

      # INVENTORY: nixos.16.1
      checks.inventory-nixos-16-1 = mkEval "nixos.16.1" (
        builtins.all (name: cfg.desktop.ojuny.wallpaper ? ${name}) [
          "default"
          "directory"
          "presets"
          "selected"
          "set"
          "userWallpapers"
        ]
      );

      # INVENTORY: nixos.16.2
      checks.inventory-nixos-16-2 = mkEval "nixos.16.2" (
        lib.hasSuffix "/user" cfg.desktop.ojuny.wallpaper.directory
      );

      # INVENTORY: nixos.17.1
      checks.inventory-nixos-17-1 = mkEval "nixos.17.1" (
        let
          names = map (p: p.name) cfg.environment.systemPackages;
        in
        builtins.elem "ojuny-mango" names && builtins.elem "ojuny-snap" names
      );

      # INVENTORY: nixos.17.2
      checks.inventory-nixos-17-2 = mkEval "nixos.17.2" (
        builtins.any (name: lib.hasPrefix "hello" name) (
          map (p: p.name) helloCfg.environment.systemPackages
        )
      );

      # INVENTORY: nixos.18.1
      checks.inventory-nixos-18-1 = mkEval "nixos.18.1" (
        cfg.systemd.user.services.ojuny-config.wantedBy == [ "basic.target" ]
        && cfg.systemd.user.services.ojuny-config.before == [ "systemd-tmpfiles-setup.service" ]
      );

      # INVENTORY: nixos.18.2
      checks.inventory-nixos-18-2 = mkEval "nixos.18.2" (
        cfg.systemd.user.services.ojuny-config.serviceConfig.Type == "oneshot"
        && cfg.systemd.user.services.ojuny-config.unitConfig.DefaultDependencies == false
        && cfg.systemd.user.services.ojuny-config.serviceConfig.RemainAfterExit == true
      );

      # INVENTORY: nixos.18.3
      checks.inventory-nixos-18-3 = mkEval "nixos.18.3" (
        let
          triggers = cfg.systemd.user.services.ojuny-config.restartTriggers;
        in
        builtins.length triggers >= 4 && builtins.any (p: lib.hasSuffix "-ojuny.toml" (toString p)) triggers
      );

      # INVENTORY: nixos.18.4
      checks.inventory-nixos-18-4 = mkEval "nixos.18.4" (
        !(builtins.any (
          p: lib.hasInfix "ojuny-dux-session" (toString p)
        ) sessionEmptyCfg.systemd.user.services.ojuny-config.restartTriggers)
      );

      # INVENTORY: nixos.19.1
      checks.inventory-nixos-19-1 = pkgs.runCommand "check-inventory-nixos-19-1" { } ''
        grep -q '^Exec=.*/bin/ojuny-mango' ${sessionPkg}/share/wayland-sessions/ojuny.desktop
        touch $out
      '';

      # INVENTORY: nixos.19.2
      checks.inventory-nixos-19-2 = pkgs.runCommand "check-inventory-nixos-19-2" { } ''
        grep -q '^DesktopNames=mango;wlroots' ${sessionPkg}/share/wayland-sessions/ojuny.desktop
        touch $out
      '';

      # INVENTORY: nixos.19.3
      checks.inventory-nixos-19-3 = mkEval "nixos.19.3" (
        cfg.services.displayManager.defaultSession == "ojuny"
      );

      # INVENTORY: nixos.19.4
      checks.inventory-nixos-19-4 = mkEval "nixos.19.4" (
        sessionPkg.passthru.providedSessions == [ "ojuny" ]
      );

      # INVENTORY: nixos.20.1
      checks.inventory-nixos-20-1 = mkEval "nixos.20.1" (
        noFileManager.xdg.mime.defaultApplications == { }
      );

      # INVENTORY: nixos.20.2
      checks.inventory-nixos-20-2 = mkEval "nixos.20.2" (
        builtins.all (value: value == "org.gnome.Nautilus.desktop") (
          builtins.attrValues nautilusCfg.xdg.mime.defaultApplications
        )
      );

      # INVENTORY: nixos.20.3
      checks.inventory-nixos-20-3 = mkEval "nixos.20.3" (
        mimeUserCfg.xdg.mime.defaultApplications."inode/directory" == "fixture.desktop"
      );

      # INVENTORY: nixos.21.1
      checks.inventory-nixos-21-1 = mkEval "nixos.21.1" (
        cfg.xdg.portal.enable == true && cfg.xdg.portal.wlr.enable == true
      );

      # INVENTORY: nixos.21.2
      checks.inventory-nixos-21-2 = mkEval "nixos.21.2" (
        cfg.xdg.portal.wlr.settings.screencast.chooser_type == "simple"
        && lib.hasSuffix "/bin/wlr-chooser" cfg.xdg.portal.wlr.settings.screencast.chooser_cmd
      );

      # INVENTORY: nixos.21.3
      checks.inventory-nixos-21-3 = mkEval "nixos.21.3" (
        let
          names = map (p: p.name) cfg.xdg.portal.extraPortals;
        in
        builtins.any (name: lib.hasPrefix "xdg-desktop-portal-wlr" name) names
        && builtins.any (name: lib.hasPrefix "xdg-desktop-portal-gtk" name) names
      );

      # INVENTORY: nixos.21.4
      checks.inventory-nixos-21-4 = mkEval "nixos.21.4" (
        let
          names = map (p: p.name) cfg.xdg.portal.extraPortals;
        in
        builtins.any (name: lib.hasInfix "dux-files" name) names
        && cfg.xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" == "dfiles"
        && !(builtins.any (name: lib.hasInfix "dux-files" name) (
          map (p: p.name) portalOffCfg.xdg.portal.extraPortals
        ))
      );

      # INVENTORY: nixos.22.1
      checks.inventory-nixos-22-1 = mkEval "nixos.22.1" (
        cfg.systemd.user.services ? dfiles
        && !(noFileManager.systemd.user.services ? dfiles)
        && !(nautilusFilesCfg.systemd.user.services ? dfiles)
      );

      # INVENTORY: nixos.22.2
      checks.inventory-nixos-22-2 = mkEval "nixos.22.2" (
        lib.hasSuffix "dfiles run --session --hidden --keep-running" cfg.systemd.user.services.dfiles.serviceConfig.ExecStart
        && cfg.systemd.user.services.dfiles.serviceConfig.Restart == "on-failure"
        && cfg.systemd.user.services.dfiles.serviceConfig.RestartSec == 2
      );

      # INVENTORY: nixos.22.3
      checks.inventory-nixos-22-3 = mkEval "nixos.22.3" (
        cfg.systemd.user.services.dfiles.partOf == [ "graphical-session.target" ]
        && cfg.systemd.user.services.dfiles.wantedBy == [ "graphical-session.target" ]
        && cfg.systemd.user.services.dfiles.stopIfChanged == false
        && cfg.systemd.user.services.dfiles.restartIfChanged == false
      );

      # INVENTORY: nixos.23.1
      checks.inventory-nixos-23-1 = mkEval "nixos.23.1" (
        cfg.security.polkit.enable
        && cfg.programs.kdeconnect.enable
        && cfg.programs.xwayland.enable
        && cfg.services.graphical-desktop.enable
        && cfg.services.gvfs.enable
        && cfg.programs.ssh.startAgent
      );

      # INVENTORY: nixos.23.2
      checks.inventory-nixos-23-2 = mkEval "nixos.23.2" (
        cfg.environment.etc."environment.d/50-ssh-agent.conf".text
        == "SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/ssh-agent\n"
      );

      # INVENTORY: nixos.23.3
      checks.inventory-nixos-23-3 = mkEval "nixos.23.3" (kdeOffCfg.programs.kdeconnect.enable == false);

      # INVENTORY: nixos.24.1
      checks.inventory-nixos-24-1 = mkEval "nixos.24.1" (
        !(builtins.tryEval (builtins.deepSeq stylixMissingCfg.system.build.toplevel true)).success
      );

      # INVENTORY: nixos.24.2
      checks.inventory-nixos-24-2 = mkEval "nixos.24.2" (cfgStylix.system.build.toplevel.drvPath != "");

      # INVENTORY: nixos.24.3
      checks.inventory-nixos-24-3 = mkEval "nixos.24.3" (cfg.system.build.toplevel.drvPath != "");

      # INVENTORY: nixos.25.1
      checks.inventory-nixos-25-1 = mkEval "nixos.25.1" (
        cfgStylix.stylix.image == cfgStylix.desktop.ojuny.wallpaper.selected
      );

      # INVENTORY: nixos.25.2
      checks.inventory-nixos-25-2 = mkEval "nixos.25.2" (
        lib.hasSuffix "-preset-city.png" stylixUserImage.stylix.image
      );
    };
}
