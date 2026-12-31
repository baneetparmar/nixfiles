#| The desktop suite offers both Wayland sessions. Override one switch on
#| the host to keep just one session. The login manager defaults to SDDM.
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "suites.desktop";
  description = "Offer Hyprland and Niri in the login manager with portals, Firefox, compressed swap and power profiles.";
  enables = [
    "desktops.displayManager"
    "desktops.hyprland"
    "desktops.niri"
    "apps.firefox"
    "apps.neovim"
  ];
  settings = {
    # Each compositor registers its own portal. Keep the shared fallback
    # here without pulling Hyprland into a Niri-only installation.
    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde pkgs.xdg-desktop-portal-gtk ];
    };
    zramSwap = {
      enable = true;
      memoryPercent = 200;
    };
    services = {
      gvfs.enable = true;
      udisks2.enable = true;
      power-profiles-daemon.enable = true;
    };
  };
}
