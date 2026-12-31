{
  lib,
  namespace,
  config,
  options,
  pkgs,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.services.openrgb;
in
{
  options.${namespace}.services.openrgb = with types; {
    enable = mkBoolOpt false "Run the OpenRGB service to control device lighting.";
    withPlugins = mkBoolOpt false
      "Use the OpenRGB package with all plugins when services.openrgb.enable is true.";
  };

  config = mkIf cfg.enable {
    services.hardware.openrgb.enable = true;
    services.hardware.openrgb.package = mkIf cfg.withPlugins pkgs.openrgb-with-all-plugins;
  };
}
