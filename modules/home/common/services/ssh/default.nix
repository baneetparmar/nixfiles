{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.ssh";
  description = "Link the SSH keys supplied by SOPS and use the github_personal key for connections to github.com.";
  settings = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        "*" = {
          AddKeysToAgent = "yes";
        };

        "github.com" = {
          Host = "github.com";
          User = "git";
          IdentityFile = "${config.home.homeDirectory}/.ssh/github_personal";
        };
      };
    };

    # Match the names provisioned by the system module. Link the runtime
    # targets only. Home Manager must never copy private keys to the store.
    home.file = lib.foldl' (files: key:
      let
        link = part: config.lib.file.mkOutOfStoreSymlink "/run/secrets/${key.service}/ssh/${part}";
      in files // {
        ".ssh/${key.name}".source = link "private";
        ".ssh/${key.name}.pub".source = link "public";
      }
    ) { } (import ../../../../ssh-identities.nix);
  };
}
