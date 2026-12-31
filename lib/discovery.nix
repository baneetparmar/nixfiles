{ lib, osFor }:
rec {
  /**
    Collect every default.nix below a directory in lexical traversal order.
    A parent entry point does not stop discovery of its children. Avoid
    importing them again in the parent.
  */
  collectDefaultNix = dir:
    let
      entries = builtins.readDir dir;
    in
    builtins.concatMap (
      name:
      let
        file = dir + "/${name}";
      in
      if entries.${name} == "directory" then collectDefaultNix file
      else lib.optional (name == "default.nix") file
    ) (builtins.attrNames entries);

  /**
    Read common/ first, then linux/ or darwin/ for the target. Missing
    directories are skipped. The system, home and documentation entry points
    use this same scan. Import order does not set option priority.

    ```nix
    imports = lib.custom.autoImport { inherit system; dir = ./.; };
    ```
  */
  autoImport =
    { system, dir }:
    let
      osDir = osFor system;
      subdirs = builtins.filter (d: builtins.pathExists (dir + "/${d}")) [
        "common"
        osDir
      ];
    in
    builtins.concatMap (d: collectDefaultNix (dir + "/${d}")) subdirs;
}
