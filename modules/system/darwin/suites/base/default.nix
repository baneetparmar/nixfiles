#| Packages: git curl wget
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "suites.base";
  description = "Configure Nix, set Neovim as EDITOR and install Git, curl and wget.";
  enables = [
    "nix"
    "apps.neovim"
  ];
  settings = {
    ${namespace}.apps.neovim.setDefaultEditor = lib.mkDefault true;
    environment.systemPackages = with pkgs; [ git curl wget ];
  };
}
