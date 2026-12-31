{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.fzf";
  description = "Enable interactive fuzzy search in Bash and Fish.";
  settings = {
    programs.fzf = {
      enable = true;
      enableFishIntegration = true;
      enableBashIntegration = true;
    };
  };
}
