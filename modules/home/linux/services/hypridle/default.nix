{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.hypridle";
  description = "Ask Hyprlock to lock the session after five idle minutes or before sleep. Turn the display back on after waking.";
  settings = {
    # Both compositors reach graphical-session.target. Niri runs its own
    # idle and lock commands, so keep this service in Hyprland sessions.
    systemd.user.services.hypridle.Unit.ConditionEnvironment =
      lib.mkForce [ "WAYLAND_DISPLAY" "!XDG_CURRENT_DESKTOP=niri" ];
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          ignore_dbus_inhibit = false;
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch dpms on";
          lock_cmd = "pidof hyprlock || hyprlock";
        };

        listener = [
          {
            timeout = 300;
            on-timeout = "loginctl lock-session";
          }
        ];
      };
    };
  };
}
