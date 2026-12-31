{ custom, lib, pkgs }:
let
  hosts = custom.discoverHosts ../hosts;
  linux = custom.hostsByName "linux" hosts;
  darwin = custom.hostsByName "darwin" hosts;
  imports = system: custom.autoImport { inherit system; dir = ../modules/system; };
  duplicate = { os = "linux"; hostname = "duplicate"; };
  collision = builtins.tryEval (custom.hostsByName "linux" [ duplicate duplicate ]);
  reference = import ../docs/options.nix {
    lib = lib.extend (_: _: { inherit custom; });
    namespace = "custom";
    globals = { };
    modulesDir = ./fixtures;
  };
  declared = import ../docs/options.nix {
    lib = lib.extend (_: _: { inherit custom; });
    namespace = "custom";
    globals.username = "private-test-value";
  };
  comments = import ../docs/comments.nix { inherit lib; };
  # Exercise the helper in the module system so priority and sibling merges
  # are tested with the same rules as the real host profiles.
  demo = overrides:
    let
      feature = args: { config, ... }: custom.mkFeature ({
        inherit config;
        namespace = "custom";
        description = "Test feature";
      } // args);
    in
    (lib.evalModules {
      modules = [
        (feature { path = "suites.demo"; enables = [ "apps.one" "apps.two" ]; })
        (feature { path = "apps.one"; })
        (feature { path = "apps.two"; })
        { custom = custom.featureDefaults [ "suites.demo" ]; }
        { custom = overrides; }
      ];
    }).config.custom.apps;
  tests = {
    testSharedPrefix = {
      expr = demo { };
      expected = { one.enable = true; two.enable = true; };
    };
    testLeafOverride = {
      expr = demo { apps.one.enable = false; };
      expected = { one.enable = false; two.enable = true; };
    };
    testPresetOverride = {
      expr = demo { suites.demo.enable = false; };
      expected = { one.enable = false; two.enable = false; };
    };
    testUnsupportedPlatform = {
      expr = (builtins.tryEval (custom.osFor "x86_64-unknown")).success;
      expected = false;
    };
    testPrivateComments = {
      expr = map comments.note [
        "#| First line\n#| second line\n# private\n#| not public"
        "# private\n#| not public"
        "script = \"\n#| not public\n\";"
        "  #| not public"
      ];
      expected = [ "First line second line" "" "" "" ];
    };
    testDetachedBlock = {
      expr = (builtins.tryEval (comments.docBlock {
        text = "/** Previous helper. */\nother = 1;\nf = 2;";
        file = "example.nix";
        line = 3;
        name = "f";
      })).success;
      expected = false;
    };
    testPublicExamples = {
      expr = lib.all (os:
        let
          account = lib.findFirst (o: o.name == "custom.user.name") { } declared.system.${os};
        in
        account.default == null && account.example != "" && !(lib.hasInfix "private-test-value" account.example)
      ) [ "linux" "darwin" ];
      expected = true;
    };
    testUnlistedExamplesStayPrivate = {
      expr = builtins.any (row: row ? example) reference.home.linux;
      expected = false;
    };
    testReference = {
      expr = map (row: [ row.name row.default row.sources ]) reference.home.linux;
      expected = [
        [ "custom.example.enable" "false" [ "modules/home/common/example/default.nix" ] ]
        [ "custom.example.label" null [ "modules/home/common/example/default.nix" ] ]
      ];
    };
    testSharedReference = {
      expr = reference.home.linux == reference.home.darwin && reference.system.linux == [ ];
      expected = true;
    };
    testLinux = {
      expr = linux.the-world-engine.system;
      expected = "x86_64-linux";
    };
    testDarwin = {
      expr = darwin.spirit-of-eternity.system;
      expected = "x86_64-darwin";
    };
    testDuplicate = {
      expr = collision.success;
      expected = false;
    };
    testCommon = {
      expr = map (system: builtins.elem ../modules/system/common/home/default.nix (imports system)) [
        "x86_64-linux"
        "x86_64-darwin"
      ];
      expected = [ true true ];
    };
    testIsolation = {
      expr = builtins.elem ../modules/system/linux/user/default.nix (imports "x86_64-darwin");
      expected = false;
    };
    testHome = {
      expr = map (system: custom.homeDir system "test") [ "x86_64-linux" "x86_64-darwin" ];
      expected = [ "/home/test" "/Users/test" ];
    };
  };
  failures = lib.runTests tests;
in
assert lib.assertMsg (failures == [ ]) "Library tests failed: ${builtins.toJSON failures}";
pkgs.runCommand "nixfiles-library-tests" { } "touch $out"
