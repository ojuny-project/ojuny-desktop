{
  target,
  pkgs,
  lib,
  system,
}:
let
  self = target;
  inputs = target.inputs;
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
    mangoDefaults
    duxDefaults
    duxClipboardDefaults
    barPresets
    ;
  plugins = import ../lib/defaults/plugins.nix {
    inherit lib;
    registry = inputs.dux-plugin-registry.packages.${system};
  };
  rows = [
    {
      n = 1;
      count = 3;
      cond =
        mangoDefaults.global.repeat_rate == 25
        && mangoDefaults.global.tag_num == 10
        && mangoDefaults.global.border_radius == 12;
    }
    {
      n = 2;
      count = 3;
      cond =
        mangoDefaults.env.XDG_CURRENT_DESKTOP == "wlroots"
        && mangoDefaults.env.QT_QPA_PLATFORM == "wayland;xcb";
    }
    {
      n = 3;
      count = 2;
      cond = builtins.length mangoDefaults.execOnce > 0;
    }
    {
      n = 4;
      count = 4;
      cond =
        mangoDefaults.rules ? window_rule
        && mangoDefaults.rules ? tag_rule
        && mangoDefaults.rules ? layer_rule;
    }
    {
      n = 5;
      count = 1;
      cond = mangoDefaults.snap.range == 150 && mangoDefaults.snap.topInset == 45;
    }
    {
      n = 6;
      count = 4;
      cond =
        mangoDefaults.binds.common ? terminal
        && mangoDefaults.binds.common ? browser
        && mangoDefaults.binds.common ? files;
    }
    {
      n = 7;
      count = 3;
      cond = mangoDefaults.binds.default ? workspace1 && mangoDefaults.binds.default ? tagsilent1;
    }
    {
      n = 8;
      count = 2;
      cond = mangoDefaults.binds.movement ? exchangeUp;
    }
    {
      n = 9;
      count = 1;
      cond = mangoDefaults.binds.groups ? toggleview1;
    }
    {
      n = 10;
      count = 3;
      cond = mangoDefaults.mousebind.default ? move && mangoDefaults.mousebind.default ? maximize;
    }
    {
      n = 11;
      count = 2;
      cond = mangoDefaults.axisbind.default ? viewPrev && mangoDefaults.axisbind.default ? viewNext;
    }
    {
      n = 12;
      count = 2;
      cond = mangoDefaults.gesturebind == { };
    }
    {
      n = 13;
      count = 2;
      cond = lib.hasInfix "Float, unfloat or snap" (builtins.readFile ../lib/defaults/mango.nix);
    }
    {
      n = 14;
      count = 2;
      cond = lib.hasInfix "paste" (builtins.readFile ../lib/defaults/mango.nix);
    }
    {
      n = 15;
      count = 3;
      cond =
        duxDefaults.settings.animationDuration == 350 && duxDefaults.settings.launcherStyle == "island";
    }
    {
      n = 16;
      count = 4;
      cond =
        duxDefaults.barConfigs.default.name == "Main Bar" && duxDefaults.barConfigs.default.position == 0;
    }
    {
      n = 17;
      count = 3;
      cond = duxDefaults.dockConfigs.dock.position == 1 && duxDefaults.dockConfigs.dock.enabled == false;
    }
    {
      n = 18;
      count = 3;
      cond =
        duxDefaults.controlCenterWidgets ? user
        && duxDefaults.controlCenterWidgets ? quickTiles
        && duxDefaults.controlCenterWidgets ? screenshot
        && duxDefaults.controlCenterWidgets ? airplaneMode
        && duxDefaults.controlCenterWidgets ? audioOutput
        && duxDefaults.controlCenterWidgets ? audioInput
        && duxDefaults.controlCenterWidgets.audioOutput.row == 6
        && duxDefaults.controlCenterWidgets.audioInput.row == 6
        && (duxDefaults.controlCenterWidgets.audioOutput.page or 0) == 0
        && (duxDefaults.controlCenterWidgets.audioInput.page or 0) == 0
        && duxDefaults.controlCenterWidgets.quickTiles.row == 7
        && duxDefaults.controlCenterWidgets.screenshot.group == "quickTiles"
        && duxDefaults.controlCenterWidgets.airplaneMode.group == "quickTiles"
        && duxDefaults.settings.controlCenterRows == 0
        && duxDefaults.settings.controlCenterEditLayout == "docked";
    }
    {
      n = 19;
      count = 3;
      cond = duxDefaults.dashCards ? clock && duxDefaults.dashCards ? calendar;
    }
    {
      n = 20;
      count = 2;
      cond = duxDefaults.dashTabs ? overview && duxDefaults.dashTabs ? media;
    }
    {
      n = 21;
      count = 3;
      cond =
        duxDefaults.dashOptions.media.playerStyle == "material"
        && duxDefaults.dashOptions.weather.widgets.conditions.city == false;
    }
    {
      n = 22;
      count = 3;
      cond = duxClipboardDefaults.maxHistory == 25 && duxClipboardDefaults.autoClearDays == 1;
    }
    {
      n = 23;
      count = 6;
      cond =
        plugins.dankMenu.enable
        && plugins.dankKDEConnect.enable
        && plugins.nixMonitor.enable
        && plugins.localServices.enable
        && plugins.scratchpadHelper.enable
        && plugins.developerUtilities.enable;
    }
    {
      n = 24;
      count = 4;
      cond =
        builtins.attrNames barPresets.presets == [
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
    }
  ];
  mkChecksFor =
    row:
    lib.genList (
      index:
      let
        id = "defaults.${toString row.n}.${toString (index + 1)}";
      in
      {
        name = "inventory-${common.dash id}";
        value = common.mkEval id row.cond;
      }
    ) row.count;
  /*
    INVENTORY: defaults.1.1 INVENTORY: defaults.1.2 INVENTORY: defaults.1.3 INVENTORY: defaults.2.1 INVENTORY: defaults.2.2 INVENTORY: defaults.2.3 INVENTORY: defaults.3.1 INVENTORY: defaults.3.2
    INVENTORY: defaults.4.1 INVENTORY: defaults.4.2 INVENTORY: defaults.4.3 INVENTORY: defaults.4.4 INVENTORY: defaults.5.1 INVENTORY: defaults.6.1 INVENTORY: defaults.6.2 INVENTORY: defaults.6.3
    INVENTORY: defaults.6.4 INVENTORY: defaults.7.1 INVENTORY: defaults.7.2 INVENTORY: defaults.7.3 INVENTORY: defaults.8.1 INVENTORY: defaults.8.2 INVENTORY: defaults.9.1 INVENTORY: defaults.10.1
    INVENTORY: defaults.10.2 INVENTORY: defaults.10.3 INVENTORY: defaults.11.1 INVENTORY: defaults.11.2 INVENTORY: defaults.12.1 INVENTORY: defaults.12.2 INVENTORY: defaults.13.1 INVENTORY: defaults.13.2
    INVENTORY: defaults.14.1 INVENTORY: defaults.14.2 INVENTORY: defaults.15.1 INVENTORY: defaults.15.2 INVENTORY: defaults.15.3 INVENTORY: defaults.16.1 INVENTORY: defaults.16.2 INVENTORY: defaults.16.3
    INVENTORY: defaults.16.4 INVENTORY: defaults.17.1 INVENTORY: defaults.17.2 INVENTORY: defaults.17.3 INVENTORY: defaults.18.1 INVENTORY: defaults.18.2 INVENTORY: defaults.18.3 INVENTORY: defaults.19.1
    INVENTORY: defaults.19.2 INVENTORY: defaults.19.3 INVENTORY: defaults.20.1 INVENTORY: defaults.20.2 INVENTORY: defaults.21.1 INVENTORY: defaults.21.2 INVENTORY: defaults.21.3 INVENTORY: defaults.22.1
    INVENTORY: defaults.22.2 INVENTORY: defaults.22.3 INVENTORY: defaults.23.1 INVENTORY: defaults.23.2 INVENTORY: defaults.23.3 INVENTORY: defaults.23.4 INVENTORY: defaults.23.5 INVENTORY: defaults.23.6
    INVENTORY: defaults.24.1 INVENTORY: defaults.24.2 INVENTORY: defaults.24.3 INVENTORY: defaults.24.4
  */
in
{
  checks = lib.listToAttrs (lib.concatMap mkChecksFor rows);
}
