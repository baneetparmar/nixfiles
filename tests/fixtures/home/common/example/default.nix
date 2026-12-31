{ lib, namespace, pkgs, ... }:
{
  options.${namespace}.example = {
    enable = lib.mkEnableOption "the test feature";
    label = lib.mkOption {
      type = lib.types.str;
      default = throw "Do not evaluate an arbitrary text default";
      example = throw "Do not evaluate an unreviewed example";
      description = "Example string";
    };
    token = lib.mkOption {
      type = lib.types.str;
      default = "private-test-value";
      internal = true;
    };
    hidden = lib.mkOption {
      type = lib.types.bool;
      default = true;
      visible = false;
    };
  };
  config = throw "Do not evaluate the runtime configuration";
}
