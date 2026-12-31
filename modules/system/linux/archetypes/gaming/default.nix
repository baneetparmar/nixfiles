{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "archetypes.gaming";
  description = "Combine the base, desktop and games suites. A host can turn any suite off independently.";
  enables = [
    "suites.base"
    "suites.desktop"
    "suites.games"
  ];
}
