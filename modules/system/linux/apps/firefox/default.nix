#| Packages: firefox
{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.firefox";
  description = "Install Firefox with the NixOS browser integration.";
  settings.programs.firefox.enable = true;
}
