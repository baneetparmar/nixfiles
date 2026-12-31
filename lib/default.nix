# The public API remains lib.custom. Each file has one responsibility.
{ lib, ... }:
let
  platform = import ./platform.nix { inherit lib; };
in
platform
// import ./options.nix { inherit lib; }
// import ./hosts.nix { inherit lib; }
// import ./discovery.nix { inherit lib; inherit (platform) osFor; }
