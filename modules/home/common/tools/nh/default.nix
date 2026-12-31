{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.nh";
  description = "Use nh with the checkout selected in home/common.nix and retain recent generations during cleanup.";
  settings.programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 30d --keep 3";
  };
}
