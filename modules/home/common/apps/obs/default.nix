{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.obs";
  description = "Set up OBS Studio for recording and streaming, with capture plugins on Linux.";
  settings = {
    programs.obs-studio = {
      enable = true;
      # wlrobs/obs-vaapi/obs-vkcapture/obs-pipewire-audio-capture/obs-gstreamer
      # are all Linux (wlroots/VAAPI/Vulkan/PipeWire) specific - macOS
      # screen and audio capture work natively, no plugin needed.
      plugins =
        with pkgs.obs-studio-plugins;
        lib.optionals pkgs.stdenv.isLinux [
          wlrobs
          obs-backgroundremoval
          obs-pipewire-audio-capture
          obs-vaapi
          obs-gstreamer
          obs-vkcapture
        ];
    };
  };
}
