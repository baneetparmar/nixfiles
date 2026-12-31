#| The Darwin base suite assumes an existing Intel Mac account. Match its
#| short name and UID to the account created during macOS setup.
{
  pkgs,
  config,
  namespace,
  ...
}:

{
  imports = [
    ./sops.nix

    ../../../../modules/system/import.nix
  ];

  # features.nix selects the Darwin base suite. Personal tools live in
  # home/baneetparmar/spirit-of-eternity.nix.
  config = {
    networking.computerName = config.networking.hostName;
    nixpkgs.config.allowDeprecatedx86_64Darwin = true;
    programs.fish.enable = true;
    # Check the existing account with id -u <short-name> before switching.
    # The short name also selects the home profile and owns the SOPS files.
    users.users.${config.${namespace}.user.name} = {
      uid = 501;
      shell = pkgs.fish;
    };

    # This is nix-darwin's compatibility version. Home Manager uses globals.stateVersion.
    system.stateVersion = 5;
  };
}
