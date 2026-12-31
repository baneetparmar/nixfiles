#| Choose Niri at login to try a scrolling layout. Super and Space open
#| Rofi, Super and Return open Kitty, and Super and O show the overview.
#| The bar, notifications and five-minute idle lock start with this session.
{ lib, pkgs, osConfig, namespace, ... }:
let
  # The compositor is provided by NixOS. Keep its companion files in a
  # separate directory so they never replace a global Waybar theme.
  bar = {
    layer = "top";
    position = "top";
    spacing = 12;
    modules-left = [ "niri/workspaces" "niri/window" ];
    modules-center = [ "clock" ];
    modules-right = [ "wireplumber" "network" "tray" ];
    "niri/window".max-length = 50;
    clock.format = "{:%a  %d %b   %H:%M}";
    wireplumber = {
      format = "Vol  {volume}%";
      format-muted = "Muted";
      on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
    };
    network = {
      format-wifi = "{essid}  {signalStrength}%";
      format-ethernet = "Wired";
      format-disconnected = "Offline";
    };
    tray.spacing = 10;
  };
in
{
  config = lib.mkIf osConfig.${namespace}.desktops.niri.enable {
    xdg.configFile = {
      "niri/config.kdl".source = ./config.kdl;
      "niri/waybar.json".text = builtins.toJSON bar;
      "niri/waybar.css".source = ./waybar.css;
    };
    home.packages = with pkgs; [
      waybar
      mako
      swaybg
      swayidle
      swaylock
      wireplumber
      wl-clipboard
    ];
  };
}
