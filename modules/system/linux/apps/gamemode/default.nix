#| Packages: gamemode
{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.gamemode";
  description = "Allow games to request temporary GameMode optimizations.";
  settings.programs.gamemode.enable = true;
}
