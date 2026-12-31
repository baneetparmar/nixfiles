#| Packages: font-awesome fira-sans jetbrains-mono fantasque-sans-mono noto-fonts
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "system.fonts";
  default = true;
  description = "Install shared desktop and terminal fonts.";
  settings = {
    environment.systemPackages = with pkgs; [
      font-awesome
      fira-sans
      nerd-fonts.fira-code
      jetbrains-mono
      fantasque-sans-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
  };
}
