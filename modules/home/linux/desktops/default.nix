#| Each Wayland session uses the same PolicyKit prompt. Niri and Hyprland
#| start their own bars and lockers only after the user chooses a session.
{ lib, osConfig, namespace, ... }:
let
  desktops = osConfig.${namespace}.desktops;
in
{
  config = lib.mkIf (desktops.hyprland.enable || desktops.niri.enable) {
    services.hyprpolkitagent.enable = true;
  };
}
