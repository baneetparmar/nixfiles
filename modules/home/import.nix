{ lib, system, ... }:
{
  # A home profile imports this once. Only common/ and its OS tree are scanned.
  # The same option path can also exist in the separate system configuration.
  imports = lib.custom.autoImport {
    inherit system;
    dir = ./.;
  };
}
