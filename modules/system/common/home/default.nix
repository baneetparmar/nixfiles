#| The login and effective network name select the home profile. If the host
#| name changes, rename the profile file as well.
{
  config,
  lib,
  inputs,
  outputs,
  namespace,
  globals,
  system,
  ...
}:
let
  cfg = config.${namespace};
  username = cfg.user.name;
  hm = inputs.home-manager;
in
{
  imports = [
    (if lib.${namespace}.osFor system == "darwin" then hm.darwinModules.home-manager else hm.nixosModules.home-manager)
  ];

  options.${namespace}.home.enable = lib.${namespace}.mkBoolOpt true
    "Load home/<user>/<hostname>.nix as part of the system build. Set this to false to skip the profile and its user Nix settings.";

  config = lib.mkIf cfg.home.enable {
    home-manager = {
      # The resolved account and network name must match the path on disk.
      # If either changes, move the profile or disable custom.home.enable.
      users.${username} = import ../../../../home/${username}/${config.networking.hostName}.nix;
      # Keep the user-owned token include out of the daemon's configuration.
      sharedModules = [
        {
          nix.extraOptions = lib.mkIf cfg.nix.enable ''
            !include ${config.sops.templates.github_access_token_prelude.path}
          '';
        }
      ];
      # Reuse the host package set, including the local, unstable and NUR overlays.
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bkp";
      extraSpecialArgs = {
        inherit inputs outputs globals namespace system username;
      };
    };
  };
}
