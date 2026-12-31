#| The author and signing key here apply to both users. Changing system
#| contact metadata does not change the identity used for Git commits.
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.git";
  description = "Configure Git LFS, author details, Neovim and signed commits. The signing key must be available in the user's GPG keyring.";
  settings = {
    programs.git = {
      enable = true;
      lfs.enable = true;

      settings = {
        # Both home profiles use this identity. Changing custom.user.email
        # does not change Git. Match signingkey to the key imported by tools/gpg.
        user = {
          name = "Baneet Parmar";
          email = "baneetparmar7@gmail.com";
          signingkey = "6EA2F1751B672D69";
        };

        init.defaultBranch = "main";
        core.editor = "nvim";
        commit.gpgsign = true;
      };
    };

    home.packages = with pkgs; [
      lazygit
      gitmoji-cli
    ];
  };
}
