{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "dev.core";
  description = "Install Make, Python and Rustup with GCC and glibc on Linux or Clang on macOS.";
  settings = {
    home.packages =
      with pkgs;
      [
        gnumake
        python3
        rustup
      ]
      ++ [
        (lib.${namespace}.forPlatform pkgs {
          linux = gcc;
          darwin = clang;
        })
      ]
      ++ lib.${namespace}.ifLinux pkgs "glibc";
  };
}
