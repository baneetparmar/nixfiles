{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "suites.media";
  description = "Install FFmpeg with OpenGL and non-free codec support.";
  settings = {
    environment.systemPackages = [
      (pkgs.ffmpeg-full.override {
        withUnfree = true;
        withOpengl = true;
      })
    ];

  };
}
