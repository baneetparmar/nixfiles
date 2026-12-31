{
  lib,
  namespace,
  config,
  options,
  pkgs,
  ...
}:
with lib;
with lib.${namespace};
let
  cfg = config.${namespace}.user;

  # A requested group is added only when a module defines it on this host.
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  options.${namespace}.user = with types; {
    name = mkOption {
      type = str;
      default = "shadow";
      example = "alex";
      description = "Create the Linux account and select its home profile. The default login is used unless the host overrides it.";
    };
    fullName = mkOption {
      type = str;
      default = "Baneet Parmar";
      example = "Alex Example";
      description = "Record the display name as metadata. Set the Git author separately in the home Git module.";
    };
    email = mkOption {
      type = str;
      default = "eraseableshadow@gmail.com";
      example = "alex@example.org";
      description = "Record a contact address. Git commits use the email in the home Git module.";
    };
    prompt-init = mkBoolOpt true
      "Show a Krabby greeting at interactive Fish startup. The Linux base suite turns this off.";
    extraGroups = mkOption {
      type = listOf str;
      default = [ ];
      example = [ "audio" "video" ];
      description = "Add existing groups alongside wheel. Enabling the VM module adds libvirtd separately.";
    };
    extraOptions = mkOption {
      type = attrs;
      default = { };
      example = { description = "Local account"; };
      description = "Override fields on the Linux account. Setting extraGroups here replaces the list built by this user module, including wheel.";
    };
  };

  config = {
    programs.fish.enable = true;

    users.users.${cfg.name} = {
      isNormalUser = true;

      inherit (cfg) name;

      home = "/home/${cfg.name}";
      group = "users";
      shell = pkgs.fish;
      extraGroups = [ "wheel" ] ++ ifTheyExist cfg.extraGroups;
    } // cfg.extraOptions;
  };

}
