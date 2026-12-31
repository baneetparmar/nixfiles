# Evaluate the project's option declarations only. Importing runtime modules
# here would pull in overlays, secrets and both system configurations.
{ lib, namespace, globals, modulesDir ? ../modules }:
let
  inherit (lib.${namespace}) autoImport;

  # Keep the real module path on each declaration. Lazily reject dependencies
  # on runtime arguments so new option types cannot silently use mock values.
  declarations = system: file:
    { config, options, ... }:
    let
      module = import file;
      args = { inherit lib namespace globals system config options; };
      required = lib.filterAttrs (name: optional: !optional || args ? ${name}) (builtins.functionArgs module);
      supplied = lib.mapAttrs (name: _:
        args.${name} or (throw "Option declaration in ${toString file} needs runtime argument ${name}")
      ) required;
      result = if builtins.isFunction module then module supplied else module;
    in
    {
      _file = "modules/" + lib.removePrefix (toString modulesDir + "/") (toString file);
      options = result.options or { };
    };

  # Only reviewed system examples are public. Never substitute the real
  # account defaults when an example is missing. Other examples stay local.
  publicExamples = map (suffix: "${namespace}.${suffix}") [
    "user.name"
    "user.fullName"
    "user.email"
    "user.extraGroups"
    "user.extraOptions"
    "desktops.displayManager.dm"
  ];

  describe = scope: option:
    let
      name = lib.showOption option.loc;
      value = option.default or null;
      type = option.type.name;
      safeDefault =
        if !(option ? default) then "No default"
        else if type == "bool" && builtins.isBool value then lib.boolToString value
        else if name == "${namespace}.desktops.displayManager.dm" && builtins.elem value [ "sddm" "gdm" ] then builtins.toJSON value
        else if type == "listOf" && builtins.isList value && value == [ ] then "[ ]"
        else if type == "attrs" && builtins.isAttrs value && value == { } then "{ }"
        else null;
      evaluated = builtins.tryEval safeDefault;
      publishExample = scope == "system" && builtins.elem name publicExamples && option ? example;
    in
    {
      inherit name;
      type = option.type.description;
      description = option.description or "";
      default = if evaluated.success then evaluated.value else null;
      sources = option.declarations;
    } // lib.optionalAttrs ((option.enables or [ ]) != [ ]) {
      inherit (option) enables;
    } // lib.optionalAttrs publishExample {
      example =
        assert lib.assertMsg (option.type.check option.example) "Invalid example for ${name}";
        lib.generators.toPretty { multiline = false; } option.example;
    };

  evaluate = scope: os:
    let
      system = "x86_64-${os}";
      files = autoImport { inherit system; dir = modulesDir + "/${scope}"; };
      evaluated = lib.evalModules { modules = map (declarations system) files; };
      options = lib.collect lib.isOption (evaluated.options.${namespace} or { });
      public = option: (option.visible or true) == true && !(option.internal or false);
    in
    map (describe scope) (builtins.filter public options);
in
lib.genAttrs [ "system" "home" ] (scope: lib.genAttrs [ "linux" "darwin" ] (evaluate scope))
