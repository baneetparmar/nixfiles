{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "apps.mpv";
  description = "Configure mpv for Wayland playback with hardware decoding.";
  settings = {
    programs.mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [ autoload ];
      config = {
        profile = "gpu-hq";
        vo = "gpu-next";
        target-colorspace-hdr = "auto";
        target-colorspace-hint = "auto";
        hwdec = "auto";
        sub-file-paths = "$HOME/Videos/.subtitles/";
        gpu-api = "vulkan";
        gpu-context = "waylandvk";
      };
    };
  };
}
