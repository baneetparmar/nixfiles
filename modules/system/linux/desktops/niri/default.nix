#| Packages: niri xwayland-satellite |
#| NixOS supplies the compositor and screen sharing. Home Manager supplies
#| the KDL file and session tools. The X11 bridge starts on demand.
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "desktops.niri";
  description = "Offer Niri in the login manager with its portal, X11 compatibility and a matching Home Manager configuration.";
  settings = {
    # The pinned NixOS module registers niri-session, screen sharing and
    # the swaylock PAM service. Niri starts the X11 bridge on demand.
    programs.niri.enable = true;
    environment.systemPackages = [ pkgs.xwayland-satellite ];
  };
}
