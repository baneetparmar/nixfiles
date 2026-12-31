#| Packages: gamescope-wsi |
#| Gamescope has its own output and refresh rate. Check its arguments
#| alongside the Hyprland monitor and wallpaper when changing displays.
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.gamescope";
  description = "Launch Gamescope with HDR on DP-2 at 1920×1080 and 165 Hz. Hyprland sets its desktop mode separately.";
  settings = {
    programs.gamescope = {
      enable = true;
      package = pkgs.gamescope-wsi.override { enableExecutable = true; };
      env = {
        ENABLE_HDR_WSI = "1";
        DXVK_HDR = "1";
        ENABLE_GAMESCOPE_WSI = "1";
      };
      # These settings apply to Gamescope. Hyprland has its own mode in
      # modules/home/linux/desktops/hyprland. Check both when changing displays.
      args = [
        "-W 1920"
        "-H 1080"
        "-O DP-2"
        "-r 165"
        "-f"
        "--hdr-enabled"
        "--hdr-itm-enable"
        "--hide-cursor-delay 3000"
        "--fade-out-duration 200"
      ];
    };

  };
}
