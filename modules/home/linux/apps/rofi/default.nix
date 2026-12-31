{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.rofi";
  description = "Install the Rofi launcher with the local black theme.";
  settings = {
    programs.rofi.enable = true;
    programs.rofi.package = pkgs.rofi;
    programs.rofi.theme = "black.rasi";

    xdg.configFile."rofi/black.rasi".source = ./black.rasi;
  };
}
