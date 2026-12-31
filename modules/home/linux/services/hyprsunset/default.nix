{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.hyprsunset";
  description = "Start Hyprsunset to control the display's color temperature.";
  settings = {
    # Both compositors reach graphical-session.target. Niri runs its own
    # idle and lock commands, so keep this service in Hyprland sessions.
    systemd.user.services.hyprsunset.Unit.ConditionEnvironment =
      lib.mkForce [ "WAYLAND_DISPLAY" "!XDG_CURRENT_DESKTOP=niri" ];
    services.hyprsunset.enable = true;
  };
}
