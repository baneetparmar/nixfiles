#| Packages: lutris mangohud winetricks wineWowPackages.stable wineWowPackages.waylandFull
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "suites.games";
  description = "Enable Steam, GameMode and Gamescope. Also install Lutris, MangoHud, Wine and Winetricks.";
  enables = [
    "apps.steam"
    "apps.gamescope"
    "apps.gamemode"
  ];
  settings.environment.systemPackages = with pkgs; [
    lutris
    mangohud
    winetricks
    wineWowPackages.stable
    wineWowPackages.waylandFull
  ];
}
