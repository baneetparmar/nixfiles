<div class="kicker">NixOS · x86_64-linux</div>

# the-world-engine

The [gaming profile](options.md#system-linux-custom.archetypes.gaming.enable) combines the base, desktop and games suites. This machine offers full Hyprland through UWSM and the [Niri session](niri.md). It uses an AMD GPU, a CachyOS kernel and GRUB.

!!! danger "Verify storage before installing"
    The Disko layout targets `/dev/nvme0n1`. Applying it can erase that disk. Review the hardware and disk files on any new machine. The build command below does not partition disks.

## Build and test

```sh
nix build --no-link .#nixosConfigurations.the-world-engine.config.system.build.toplevel
```

After checking [account access](access.md), test the new generation on an existing installation.

```sh
sudo nixos-rebuild test --flake .#the-world-engine
```

Check login, Polkit prompts, audio and networking. The firewall is enabled. Steam requests ports for Remote Play and local transfers. Check any extra inbound services you use before switching permanently.

```sh
sudo nixos-rebuild switch --flake .#the-world-engine
```

## Pick a session

After switching, sign out and choose Hyprland or Niri at the login screen. Hyprland retains the wallpaper, plugins and animations. Niri uses its own bar and shortcuts. [Read the Niri guide](niri.md) to select just one session.

## Hyprland keys

| Shortcut | Action |
| --- | --- |
| Super + Return | Open Kitty |
| Super + Space | Toggle Rofi |
| Super + L | Lock the session |
| Super + S | Save to `~/Pictures/Screenshots` |
| Super + Shift + S | Select a region. Escape cancels. |

## Display and session files

Run `hyprctl monitors` inside Hyprland to check the active output. The desktop and Gamescope have separate settings.

| Setting | File |
| --- | --- |
| Hyprland desktop at 1920×1080, 144 Hz and the wallpaper output | `modules/home/linux/desktops/hyprland/default.nix` |
| Gamescope at 1920×1080, 165 Hz with HDR | `modules/system/linux/apps/gamescope/default.nix` |
| PipeWire clock rate and buffer sizes | `modules/system/linux/hardware/audio/default.nix` |

Both display configurations target `DP-2`. If the connector changes, also update the wallpaper command in `exec-once`. The [Ax-Shell module](options.md#home-linux-custom.misc.ax-shell.enable) supplies dependencies. The startup command expects the separate file `~/.config/Ax-Shell/main.py` to exist.
