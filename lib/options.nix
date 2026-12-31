{ lib }:
rec {
  /**
    Declare a typed option with a default and a public description.
    The description appears in the generated module reference.

    ```nix
    options.custom.demo.label = lib.custom.mkOpt lib.types.str "work" "Label shown in the menu.";
    ```
  */
  mkOpt =
    type: default: description:
    lib.mkOption { inherit type default description; };

  /**
    Declare a typed option without a description. Prefer mkOpt for settings
    that users can change. Omitting the description does not hide the option.
  */
  mkOpt' = type: default: mkOpt type default null;

  /**
    Declare a switch. Use lib.mkIf to guard the settings it controls.

    ```nix
    options.custom.demo.enable = lib.custom.mkBoolOpt false "Install jq for JSON queries.";
    config = lib.mkIf config.custom.demo.enable { home.packages = [ pkgs.jq ]; };
    ```
  */
  mkBoolOpt = mkOpt lib.types.bool;

  /**
    Declare a boolean without a description, for example lib.custom.mkBoolOpt' false.
  */
  mkBoolOpt' = mkOpt' lib.types.bool;

  /** Assign a whole option group, for example custom.tools.git = lib.custom.enabled. */
  enabled = {
    enable = true;
  };

  /** Set enable to false. This has normal priority, so it cannot override a conflicting true. */
  disabled = {
    enable = false;
  };

  /**
    Turn dotted module paths into enable flags at default priority. An
    explicit host or user setting takes precedence, including false.

    ```nix
    custom = lib.custom.featureDefaults [ "apps.firefox" "apps.steam" ];
    ```
  */
  featureDefaults = paths:
    let
      enable = path:
        assert lib.assertMsg (builtins.match "[a-zA-Z_][a-zA-Z0-9_-]*(\\.[a-zA-Z_][a-zA-Z0-9_-]*)*" path != null)
          "Expected a dotted feature path, got '${path}'";
        lib.setAttrByPath (lib.splitString "." path ++ [ "enable" ]) (lib.mkDefault true);
    in
    lib.foldl' lib.recursiveUpdate { } (map enable paths);

  /**
    Declare a switch (off unless default is set) and guard its settings.
    Each entry in enables becomes a lower-priority default and a link
    in the generated architecture map.
    Use a normal options block for modules that need more than one switch.

    ```nix
    lib.custom.mkFeature {
      inherit config namespace;
      path = "apps.example";
      description = "Install a JSON query tool.";
      settings.environment.systemPackages = [ pkgs.jq ];
    }
    ```
  */
  mkFeature =
    { config, namespace, path, description, default ? false, enables ? [ ], settings ? { } }:
    let
      key = [ namespace ] ++ lib.splitString "." path ++ [ "enable" ];
      # Extra declaration metadata stays available to lib.evalModules even
      # when the documentation build omits the runtime config entirely.
      option = mkBoolOpt default description // { inherit enables; };
    in
    {
      options = lib.setAttrByPath key option;
      config = lib.mkIf (lib.getAttrFromPath key config) (lib.mkMerge (
        [ settings ] ++ lib.optional (enables != [ ]) { ${namespace} = featureDefaults enables; }
      ));
    };
}
