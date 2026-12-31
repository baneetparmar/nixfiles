{
  lib,
  namespace,
  config,
  options,
  globals,
  pkgs,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.user;
in
{
  options.${namespace}.user = with types; {
    name = mkOption {
      type = str;
      default = globals.username;
      example = "alex";
      description = "Choose the existing macOS short name for system.primaryUser and the home profile. Check the UID in the host file.";
    };
    fullName = mkOption {
      type = str;
      default = "Baneet Parmar";
      example = "Alex Example";
      description = "Record the display name as metadata. Set the Git author separately in the home Git module.";
    };
    email = mkOption {
      type = str;
      default = "baneetparmar7@gmail.com";
      example = "alex@example.org";
      description = "Record a contact address. Git commits use the email in the home Git module.";
    };
  };

  config = {
    # macOS user accounts already exist from Setup Assistant - nix-darwin
    # doesn't create them. This just tells nix-darwin (and home-manager)
    # which account owns system-level, per-user defaults.
    system.primaryUser = cfg.name;
  };
}
