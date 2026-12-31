# Hosts and modules

The flake discovers each `hosts/<arch>/<os>/<hostname>/default.nix`. The folder supplies the default network name. Choose a unique hostname within each OS.

## Read an existing option

Start with the **scope** in the [option reference](options.md). A system setting belongs to the machine. A Home Manager setting belongs to its user. The same name can exist in both scopes.

For example, the [system Git switch](options.md#system-linux-custom.tools.git.enable) enables Git on NixOS. The [home Git switch](options.md#home-both-custom.tools.git.enable) sets the author, signing key, editor and Git LFS. Changing the account email does not change the Git author.

In a module, `${namespace}` expands to `custom`. Both Git modules use the [helper](helpers.md) `mkFeature`. Read the arguments to see what each switch does.

| Argument | Meaning |
| --- | --- |
| `path = "tools.git"` | Declares `custom.tools.git.enable` in the module’s scope. |
| `description` | Explains the switch in the option reference. |
| `default` | Sets the initial value. Omit it to start with the switch off. |
| `settings` | Applies these settings only while the switch is on. |
| `enables` | Lists other features to enable by default, as shown in the architecture map. |

For a module with several options, declare them with `lib.mkOption` and guard the settings with `lib.mkIf`. The login manager module uses this pattern for its switch and its choice of session manager.

## Trace a setting back to a host

The [Steam switch](options.md#system-linux-custom.apps.steam.enable) defaults to `false`, yet the Linux desktop installs Steam. To see why, follow these files from the repository root.

1. `hosts/x86_64/linux/the-world-engine/features.nix` selects `archetypes.gaming`.
2. `modules/system/linux/archetypes/gaming/default.nix` enables three suites, including `suites.games`.
3. `modules/system/linux/suites/games/default.nix` lists `"apps.steam"` in `enables`.
4. `modules/system/linux/apps/steam/default.nix` enables Steam, Protontricks and the firewall rules.

Read the merged setting without switching the machine. The current profile returns `true`.

```sh
nix eval .#nixosConfigurations.the-world-engine.config.custom.apps.steam.enable
```

[Explore the diagram](architecture.md) for the complete list. Each preset uses `lib.custom.mkFeature` with a list of child switches. The helper gives them default priority. To keep the desktop without the gaming suite, add this line inside the host's existing `config` block.

```nix
custom.suites.games.enable = false;
```

An ordinary host assignment takes precedence over a preset default. If two ordinary assignments conflict, check the source of each before forcing a value.

## Change a personal setting

To enable [VS Code](options.md#home-linux-custom.apps.vscode.enable), add `vscode = enabled;` inside the existing `apps` block in `home/shadow/the-world-engine.nix`. The shorthand `enabled` means `{ enable = true; }`. Add the line once, alongside `kitty` and `mpv`.

Check the Home Manager value before and after the edit. It starts at `false` in this profile and becomes `true` after the change.

```sh
nix eval .#nixosConfigurations.the-world-engine.config.home-manager.users.shadow.custom.apps.vscode.enable
```

Run the [host build](linux.md#build-and-test) before switching. To undo the edit, remove just the new line and rebuild.

## Declare an option

Use `modules/system` for machine settings or `modules/home` for personal settings. Each tree loads its `common` directory and the matching `linux` or `darwin` directory. New modules need a `default.nix` entry point. The directory scan picks it up automatically.

For a shared user tool, create `modules/home/common/tools/jq/default.nix`. Write a public description that tells the reader what the switch changes.

```nix
#| Use jq to inspect the public JSON produced by the docs build.
{ lib, pkgs, namespace, config, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.jq";
  description = "Install jq for querying JSON files.";
  settings.home.packages = [ pkgs.jq ];
}
```

Stage the new path so the Git flake can see it.

```sh
git add modules/home/common/tools/jq/default.nix
nix run .#docs
```

Search for `jq` on the options page. The header comment also appears in [source notes](notes.md). This setting is available to both home profiles, with a default of `false`. To enable it for both users, add `"tools.jq"` to the feature list in `home/common.nix`. For the Linux user alone, add `tools.jq = enabled;` inside that profile’s `${namespace}` block.

## Add a machine

1. Create the host directory under `linux` or `darwin`. Import `../../../../modules/system/import.nix` in its entry point. Add hardware, storage and boot settings that match that machine.
2. Add an optional `features.nix` list, for example `[ "suites.base" "suites.desktop" ]` on Linux. Set `custom.user.name` if the default login does not match this machine.
3. Add `home/<username>/<hostname>.nix` and import `../common.nix` for the shared profile. To skip the profile, set `custom.home.enable = false` at system level.
4. Update the SOPS recipients and Git identity. Stage new files, run the [checks](setup.md), then build by hostname.

The flake output uses the hostname directory. The profile path uses the evaluated `networking.hostName`. If you override that value, rename the profile to match.

## What gets documented

The generator follows the same directory scan as the system. It reads direct public `custom.*` declarations from each applicable `default.nix` with `lib.evalModules`. Shared declarations appear once for both systems. A separate entry is kept when the source, platform definition or scope differs.

Declare public options directly and keep their metadata independent of the running host. The index skips runtime configuration, upstream options and modules reached only through manual imports.

The reference shows boolean defaults, the login manager selection and empty collections. Other defaults are withheld. A boolean example shows how to reverse the default. Use the evaluation commands above to see the value your host selects.

For other types, use `lib.mkOption` with a fictional `example` beside the type, default and description. See `modules/system/linux/desktops/displayManager/default.nix` for a choice between login managers. The guide uses explicit examples only for the system options listed in `publicExamples` in `docs/options.nix`. Review any new sample before adding its path to that list. Keep account details, private paths and credentials out of examples.

Run `nix build .#docs` to check the rendered guide, internal links and option coverage. See the [publishing guide](publish.md) to inspect the exported JSON or preview the site.
