{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.aria";
  description = "Save aria2 downloads in ~/Downloads and resume partial files. Queue one download at a time.";
  settings = {
    programs.aria2 = {
      enable = true;
      settings = {
        dir = "${config.home.homeDirectory}/Downloads/";
        continue = true;
        max-concurrent-downloads = 1;
        max-connection-per-server = 16;
      };
    };
  };
}
