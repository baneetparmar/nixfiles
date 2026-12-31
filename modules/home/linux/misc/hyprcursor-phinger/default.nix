{
  lib,
  namespace,
  config,
  options,
  pkgs,
  inputs,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.misc.hyprcursor-phinger;
in
{
  imports = [ inputs.hyprcursor-phinger.homeManagerModules.default ];
  options.${namespace}.misc.hyprcursor-phinger = with types; {
    enable = mkBoolOpt false "Use the Phinger cursor theme in Hyprland.";
  };
  config = mkIf cfg.enable {
    programs.hyprcursor-phinger.enable = true;
  };
}
