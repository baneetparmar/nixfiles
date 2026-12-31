{ lib, system, ... }:
{
  # Load common/ and the matching OS tree. Place a module in a subfolder
  # with a default.nix entry point. Guard optional settings with lib.mkIf.
  imports = lib.custom.autoImport {
    inherit system;
    dir = ./.;
  };
}
