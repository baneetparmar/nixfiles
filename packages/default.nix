#| Add new derivations under the correct platform guard. Both host overlays
#| and flake package outputs consume this package list.
{ pkgs, lib ? pkgs.lib, hostPlatform ? pkgs.stdenv.hostPlatform, ... }:
{
  # Add shared packages here and OS-specific ones under the guards below.
  # This file feeds both nix build .#<name> and the host package overlay.
  tabler-icons = pkgs.callPackage ./tabler-icons { };
}
// lib.optionalAttrs hostPlatform.isLinux {
  google-play-books = pkgs.callPackage ./google-play-books { };
  vulkan-hdr-layer = pkgs.callPackage ./vulkan-hdr-layer { };
  space-isolation-grub-theme = pkgs.callPackage ./space-isolation-grub-theme { };
  space-isolation-plymouth-theme = pkgs.callPackage ./space-isolation-plymouth-theme { };
}
// lib.optionalAttrs (hostPlatform.system == "x86_64-linux") {
  pomatez = pkgs.callPackage ./pomatez { };
  freedownload-manager = pkgs.callPackage ./freedownload-manager { };
}
