{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "system.xkb";
  description = "Use the US keyboard layout for X11.";
  settings = {
    services.xserver = {
      xkb.layout = "us";
    };
  };
}
