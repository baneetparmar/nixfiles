{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.kdeconnect";
  description = "Enable KDE Connect for pairing with other devices.";
  settings.programs.kdeconnect.enable = true;
}
