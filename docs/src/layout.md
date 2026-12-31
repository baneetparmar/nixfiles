## Repository layout

| Location | Responsibility |
|---|---|
| `flake.nix` | Discovers hosts and chooses the NixOS or nix-darwin builder. |
| `hosts/<arch>/<os>/<name>/` | Defines the host in `default.nix` and selects defaults in `features.nix`. |
| `modules/system/` | Configures the machine through common and platform-specific modules. |
| `modules/home/` | Configures programs and services for one user. |
| `home/<user>/<host>.nix` | Imports the shared baseline and selects personal tools. |
| `lib/` | Provides the [helpers](#helpers) for options, discovery and platform selection. |
| `packages/` and `overlays/` | Expose local packages on the platforms that support them. |

### Trace a package

The Linux host selects `archetypes.gaming`. Its `suites.games` preset enables `apps.steam`, which enables Steam and Protontricks. The switch defaults to false outside the preset. Check its merged value without switching the system.

```sh
nix eval .#nixosConfigurations.the-world-engine.config.custom.apps.steam.enable
```

To skip Steam while keeping the rest of the games suite, add this assignment inside the host's existing `config` block. Explicit assignments take precedence over preset defaults.

```nix
custom.apps.steam.enable = false;
```

### Document a feature

Put public notes at the very start of a Nix file. An optional first line lists package examples separated by spaces. End it with a vertical bar if more note lines follow. Keep ordinary comments unmarked.

```nix
#| Packages: jq |
#| Inspect the documentation metadata with jq.
{ lib, namespace, config, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.jq";
  description = "Install jq for JSON queries.";
  settings.environment.systemPackages = [ pkgs.jq ];
}
```

Place shared system modules under `modules/system/common/<group>/<name>/default.nix`. The [module index](#modules) reads their options. Add a feature path to a preset's `enables` list to connect it to the tree. For library helpers, place a `/** ... */` block directly above the exported binding.

Stage new paths and run `nix run .#docs` to preview the guide at 127.0.0.1 on port 8000. Stop and rerun after edits. Use `nix build .#docs` for a checked static site.
