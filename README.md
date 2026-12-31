# Nixfiles

Two personal systems share a flake, Home Manager and sops-nix. This guide targets the `dev` branch and the 26.05 inputs in `flake.lock`.

| Host | System | Account | Profile |
| --- | --- | --- | --- |
| [the-world-engine](hosts/x86_64/linux/the-world-engine/default.nix) | x86_64-linux | shadow | [Hyprland, Niri and gaming](home/shadow/the-world-engine.nix) |
| [spirit-of-eternity](hosts/x86_64/darwin/spirit-of-eternity/default.nix) | x86_64-darwin | baneetparmar | [Intel Mac](home/baneetparmar/spirit-of-eternity.nix) |

## Where to make a change

| Task | Start here |
| --- | --- |
| Enable an app for one user | Edit the profile above or the [shared tools](home/common.nix). Use `home.packages` for a package with no settings. |
| Change what the gaming preset installs | Follow the [gaming preset](modules/system/linux/archetypes/gaming/default.nix) to the [base](modules/system/linux/suites/base/default.nix), [desktop](modules/system/linux/suites/desktop/default.nix) and [games](modules/system/linux/suites/games/default.nix) suites. |
| Change the monitor or shortcuts | Edit the [Hyprland session](modules/home/linux/desktops/hyprland/default.nix) or [Niri bindings](modules/home/linux/desktops/niri/config.kdl). Check the separate [Gamescope display arguments](modules/system/linux/apps/gamescope/default.nix) when switching monitors. |
| Update Git authorship and signing | Edit the shared [home Git settings](modules/home/common/tools/git/default.nix) and check the [GPG import](modules/home/common/tools/gpg/default.nix). The [system Git switch](modules/system/linux/tools/git/default.nix) configures Git for NixOS. |
| Rename a user or machine | Check the [home profile lookup](modules/system/common/home/default.nix) and move the matching profile. The [user module](modules/system/linux/user/default.nix) supplies the default Linux login. |
| Add an option or a package | Follow the [module walkthrough](docs/src/layout.md), the [helper examples](lib/options.nix) or the [package list](packages/default.nix). |

### Read a setting

`${namespace}` means `custom` here. The shared profile includes `"tools.git"` in its feature list. This sets `custom.tools.git.enable = true;` at default priority. A profile can override it with `custom.tools.git.enable = false;`. The [Git module](modules/home/common/tools/git/default.nix) uses `mkFeature` to apply its `settings` only when the switch is on.

Check what the host actually selects without activating a new generation. For example, Steam defaults to `false`. The gaming preset selects the games suite, which enables [Steam](modules/system/linux/apps/steam/default.nix). This command should print `true` for the current Linux host.

```sh
nix eval .#nixosConfigurations.the-world-engine.config.custom.apps.steam.enable
```

## Before switching

- Check the Linux user's password and keep a recovery login available. Sudo requires a password, the firewall is enabled and no shared initial password is set. This configuration preserves the existing password. For fresh installs set one before rebooting.
- Verify the host's age identity. Home Manager reads the GitHub token from a user-only include. Rotate any token previously deployed with public read access. Check for an existing user `nix.conf` before activating.
- Review Disko and hardware settings for your own machine. The Linux layout targets `/dev/nvme0n1`. Never apply it to a disk containing data you want to keep.

## Check and build

Run these commands from the checkout with flakes enabled. Stage new files first so Git flakes include them.

```sh
nix flake check --no-build --no-write-lock-file
nix flake check --no-write-lock-file
```

Choose the matching host. Neither command below activates the result.

```sh
# NixOS
nix build --no-link .#nixosConfigurations.the-world-engine.config.system.build.toplevel

# Intel macOS
nix build --no-link .#darwinConfigurations.spirit-of-eternity.system
```

Use `nix develop` for the development shell and `nix fmt` to format the tree. Both Home Manager profiles use `~/.nixfiles` for the `nh` shortcuts. Preserve existing state versions when updating inputs.

## Documentation

Run `nix run .#docs` and open [127.0.0.1:8000](http://127.0.0.1:8000). For another port, run `nix run .#docs -- 8080`. Stop with Ctrl + C and rerun after editing. Stage newly created files first.

The [generator](docs/options.nix) reads direct public `custom.*` declarations using `lib.evalModules`. It separates system and Home Manager options and groups shared definitions across Linux and macOS. The reference shows declared defaults before host overrides. Free-form default values are withheld. Review descriptions, approved examples, file names and guides before publishing.

- Edit the description or sample value in the declaring module. The [walkthrough](docs/src/layout.md) explains how examples reach the reference.
- Edit the [guide pages](docs/src/) and [navigation](docs/src/page.html) for tutorials, host details and examples.
- Run `nix build .#options-json --out-link result-options` to inspect the metadata.
- Run `nix build .#docs` to generate and test the static site. Serve only the contents of `result/`.

The [workflow](.github/workflows/docs.yml) tests all branches and pull requests. Successful pushes to `main` publish to [nix.baneetparmar.in](https://nix.baneetparmar.in/). For other branches, set `PUBLISH_DOCS=true` only if you want those pushes to replace the same site. Set the Pages source to GitHub Actions and allow the intended branches in the Pages environment.

The generator uses Python Markdown and the local HTML, CSS and JavaScript in `docs/src/`. The five sections share one offline-capable `index.html`. Small redirect pages keep previous guide URLs working. The CPU filter lists the architectures of discovered hosts. Presets reflect system defaults, while package examples come from reviewed headers. They do not enumerate the runtime closure.

## Linux desktops

The desktop suite enables full Hyprland and [Niri](docs/src/install.md). Choose either at the SDDM login screen. Niri uses a [KDL config](modules/home/linux/desktops/niri/config.kdl) with Kitty, Rofi, Waybar, Mako and Swaylock. Check it with `nix build --no-link .#checks.x86_64-linux.niri` on Linux.

To keep a single session, add either `custom.desktops.hyprland.enable = false;` or `custom.desktops.niri.enable = false;` to the existing `config` block in the Linux host. Home Manager follows the system switches.

Fish respects `custom.user.prompt-init`. The Linux base suite sets it to `false` to skip launching Krabby when opening an interactive shell.

## Document a change at its source

- Start a Nix file with contiguous `#| ` lines to publish a note. Regular comments are omitted from the guide. The [layout guide](docs/src/layout.md) explains package annotations.
- Place `/** ... */` directly above an exported [library helper](lib/options.nix). Its name, documentation and source link appear in the helper reference.
- The architecture diagrams follow the [Linux](hosts/x86_64/linux/the-world-engine/features.nix) and [Darwin](hosts/x86_64/darwin/spirit-of-eternity/features.nix) feature lists and the `enables` entries in each preset. They describe defaults before overrides.
- Inspect the public comments and host lists with `nix build .#source-json --out-link result-source`. Preview the complete guide with `nix run .#docs`.

## Layout

- `flake.nix` discovers hosts and selects the NixOS or nix-darwin builder. Intel macOS uses the separate Darwin pin.
- `lib/` holds host discovery, module imports and platform helpers. [Library tests](tests/library.nix) run through the flake checks.
- `modules/{system,home}/{common,linux,darwin}` separates shared settings from OS-specific modules. Each applicable `default.nix` loads recursively.
- `home/<account>/<host>.nix` selects personal settings. Set `custom.home.enable = false` in the system to skip the user profile.
- `packages/` and `overlays/` expose local packages on compatible systems. Miru is omitted because the locked Nixpkgs removed it.
