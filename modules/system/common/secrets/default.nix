{
  inputs,
  config,
  lib,
  namespace,
  system,
  ...
}:
let
  isDarwin = lib.${namespace}.osFor system == "darwin";
  owner = config.${namespace}.user.name;
  keyPair = prefix: {
    "${prefix}/public" = { inherit owner; mode = "0444"; };
    "${prefix}/private" = { inherit owner; mode = "0400"; };
  };
  accounts = lib.foldl' (secrets: key:
    secrets // { "${key.service}/username" = { }; } // keyPair "${key.service}/ssh"
  ) { } (import ../../../ssh-identities.nix);
in
{
  imports = [
    (if isDarwin then inputs.sops-nix.darwinModules.sops else inputs.sops-nix.nixosModules.sops)
  ];

  sops = {
    defaultSopsFile = ./secrets.yaml;
    validateSopsFiles = false;

    # Provision this identity on the machine, outside the checkout.
    # Host-specific entries belong in the host's sops.nix.
    age.keyFile = if isDarwin then "/etc/sops/age/keys.txt" else "/var/lib/sops-nix/keys.txt";

    secrets = accounts // keyPair "github.com/gpg" // {
      "github.com/access_token" = { };
    };

    # SOPS replaces the placeholder at activation. The home module includes
    # the resulting file by path. Keep the token itself out of Nix expressions.
    templates.github_access_token_prelude = {
      inherit owner;
      content = ''
        access-tokens = github.com=${config.sops.placeholder."github.com/access_token"}
      '';
      mode = "0400";
    };
  };
}
