{
  lib,
  pkgs,
  inputs,
  self,
  system,
}:
let
  dash = id: lib.replaceStrings [ "." ] [ "-" ] id;

  mkEval =
    id: cond:
    if cond then
      pkgs.runCommand "check-inventory-${dash id}" { } ''
        touch $out
      ''
    else
      throw "inventory check ${id} failed";

  mkBuild = id: drv: drv;

  nixosBase = { ... }: {
    desktop.ojuny.enable = true;
    system.stateVersion = "24.11";
    fileSystems."/" = {
      device = "/dev/sda1";
      fsType = "ext4";
    };
    boot.loader.grub.devices = [ "/dev/sda" ];
  };

  nixosResultFor =
    extraModules:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        self.nixosModules.default
        nixosBase
      ]
      ++ extraModules;
    };

  nixosFor = extraModules: (nixosResultFor extraModules).config;

  nixosResult = nixosResultFor [ ];
  nixos = nixosResult.config;
  nixosOptions = nixosResult.options;
  nixosStylix = nixosFor [
    inputs.stylix.nixosModules.stylix
    ({ ... }: { desktop.ojuny.stylix.enable = true; })
  ];

  hmCompat = { lib, ... }: {
    options.xdg.mime.defaultApplications = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.str);
      default = { };
    };
  };

  hmBase = { ... }: {
    home.username = "fixture";
    home.homeDirectory = "/home/fixture";
    home.stateVersion = "24.11";
    desktop.ojuny.enable = true;
  };

  hmResultFor =
    extraModules:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      modules = [
        self.homeManagerModules.default
        hmCompat
        hmBase
      ]
      ++ extraModules;
    };

  hmFor = extraModules: (hmResultFor extraModules).config;

  hmResult = hmResultFor [ ];
  hm = hmResult.config;
  hmOptions = hmResult.options;
  hmStylixResult = hmResultFor [
    inputs.stylix.homeModules.stylix
    ({ ... }: { desktop.ojuny.stylix.enable = true; })
  ];
  hmStylix = hmStylixResult.config;

  optionsModule = import ../lib/ojuny-options.nix;
  optFor =
    extraModule:
    (lib.evalModules {
      modules = [
        optionsModule
        extraModule
      ];
    }).config.desktop.ojuny;
  opt = optFor { };

  menuLib = import ../lib/dank-menu.nix { inherit lib; };
  bindsLib = import ../lib/to-binds.nix lib;
  tomlLib = import ../lib/to-toml.nix lib;
  configLib = import ../lib/mk-config.nix { inherit lib; };
  stylixColors = import ../lib/stylix-colors.nix { inherit lib; };
  wallpaperPresets = import ../lib/wallpaper-presets.nix;
  barPresets = import ../lib/defaults/bar-presets.nix;
  mangoDefaults = import ../lib/defaults/mango.nix;
  duxDefaults = import ../lib/defaults/dux.nix;
  duxClipboardDefaults = import ../lib/defaults/dux-clipboard.nix;
  pluginsDefaults = import ../lib/defaults/plugins.nix;
in
{
  inherit
    dash
    mkEval
    mkBuild
    nixosFor
    nixosResultFor
    nixos
    nixosOptions
    nixosStylix
    hmFor
    hmResultFor
    hmResult
    hm
    hmOptions
    hmStylix
    hmStylixResult
    optFor
    opt
    menuLib
    bindsLib
    tomlLib
    configLib
    stylixColors
    wallpaperPresets
    barPresets
    mangoDefaults
    duxDefaults
    duxClipboardDefaults
    pluginsDefaults
    ;
}
