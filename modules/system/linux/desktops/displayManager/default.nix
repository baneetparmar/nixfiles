#| Packages: sddm
{
  lib,
  config,
  options,
  namespace,
  inputs,
  pkgs,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.desktops.displayManager;
in
{
  options.${namespace}.desktops.displayManager = with types; {
    enable = mkBoolOpt false "Enable the graphical login manager selected by dm.";
    dm = mkOption {
      type = enum [ "sddm" "gdm" ];
      default = "sddm";
      example = "gdm";
      description = "Select the login manager when displayManager.enable is true. The default is SDDM.";
    };
  };
  config = mkIf cfg.enable {
    services.displayManager.gdm.enable = mkIf (cfg.dm == "gdm") true;
    services.displayManager.sddm = mkIf (cfg.dm == "sddm") {
      enable = true;
      wayland.enable = false;
      theme = "where_is_my_sddm_theme";
      package = lib.mkDefault pkgs.kdePackages.sddm;
      extraPackages = with pkgs; [ qt6.qt5compat ];
      settings = {
        Theme = {
          CursorTheme = "phinger-cursors-dark";
        };
      };

    };

  };
}
