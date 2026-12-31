#| Packages: git
{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.git";
  description = "Make Git available system-wide. The home Git module sets the author and signing key.";
  settings.programs.git.enable = true;
}
