#| Packages: nix-neovim
{
  pkgs,
  config,
  options,
  namespace,
  inputs,
  lib,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.apps.neovim;
in
{
  options.${namespace}.apps.neovim = with types; {
    enable = mkBoolOpt false "Install Neovim from the pinned nix-neovim flake.";
    setDefaultEditor = mkBoolOpt false
      "Set EDITOR to nvim when apps.neovim.enable is true. Git also sets its own editor.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [ inputs.nix-neovim.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    environment.variables.EDITOR = mkIf cfg.setDefaultEditor "nvim";
  };
}
