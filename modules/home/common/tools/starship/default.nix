{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.starship";
  description = "Show the username and hostname in the Starship prompt in Fish and Bash, including local sessions.";
  settings = {
    programs.starship = {
      enable = true;
      enableTransience = true;
      enableFishIntegration = true;
      enableBashIntegration = true;
    };

    programs.starship.settings = {
      add_newline = true;

      scan_timeout = 10;

      username = {
        show_always = true;
        disabled = false;
      };

      hostname = {
        ssh_only = false;
        disabled = false;
      };
    };
  };
}
