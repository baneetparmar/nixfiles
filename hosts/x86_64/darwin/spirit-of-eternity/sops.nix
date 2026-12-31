{ ... }:
{
  # Shared entries live in modules/system/common/secrets/default.nix.
  # For a host-only entry, create an encrypted secrets.yaml beside this file.
  # sops.secrets."site/username" = { sopsFile = ./secrets.yaml; };
}
