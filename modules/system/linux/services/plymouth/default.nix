#| Packages: plymouth
{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.plymouth";
  description = "Display a Plymouth splash screen while booting.";
  settings = {
    boot.plymouth.enable = true;
  };
}
