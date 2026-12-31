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
  cfg = config.${namespace}.desktops.plasma;
in
{
  options.${namespace}.desktops.plasma = with types; {
    enable = mkBoolOpt false "Enable KDE Plasma 6 and the desktop's themes.";
    withSDDM = mkBoolOpt false
      "Select SDDM when Plasma is enabled. Leave this off to keep the login manager selected elsewhere.";
  };

  config = mkIf cfg.enable {
    services.xserver.enable = true;
    services.desktopManager.plasma6.enable = true;
    services.desktopManager.plasma6.enableQt5Integration = false;

    ${namespace}.desktops.displayManager = mkIf cfg.withSDDM {
      enable = true;
      dm = "sddm";
    };

    environment.systemPackages = with pkgs; [
      kora-icon-theme
      phinger-cursors
      graphite-kde-theme
    ];
  };
}
