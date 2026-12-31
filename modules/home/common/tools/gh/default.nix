{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.gh";
  description = "Configure the GitHub CLI to use SSH for Git operations.";
  settings = {
    programs.gh = {
      enable = true;
      extensions = with pkgs; [ gh-markdown-preview ];
      settings = {
        git_protocol = "ssh";
      };
    };
  };
}
