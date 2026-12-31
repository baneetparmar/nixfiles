#| Packages: hyprland xdg-desktop-portal-hyprland |
#| Keep the compositor, portal and DarkWindow plugin on the same input.
#| The session starts through UWSM. Keyboard shortcuts live in the home module.
{ lib, config, namespace, inputs, system, ... }:
let
  packages = inputs.hyprland.packages.${system};
  sessions = packages.hyprland.providedSessions or [ "hyprland" ];
in
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "desktops.hyprland";
  description = "Provide the full Hyprland session through UWSM, with XWayland and the matching desktop portal.";
  settings = {
    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
      package = packages.hyprland;
      portalPackage = packages.xdg-desktop-portal-hyprland;
    };
    # Prefer the UWSM login entry when the selected package provides it.
    services.displayManager.defaultSession = lib.mkDefault (
      if builtins.elem "hyprland-uwsm" sessions then "hyprland-uwsm" else "hyprland"
    );
    security.pam.services.hyprlock = { };
  };
}
