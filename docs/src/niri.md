<div class="kicker">Linux · Wayland</div>

# Niri session

The [desktop suite](options.md#system-linux-custom.suites.desktop.enable) includes Niri and full Hyprland. Niri arranges windows in a horizontal strip of columns. Move left or right to bring another column into view.

## First login

1. Review the [NixOS build and login checks](linux.md#build-and-test). Back up any existing personal `~/.config/niri/config.kdl` before Home Manager takes ownership.
2. Check the bundled KDL file with the pinned Niri package from an x86_64 Linux checkout.

    ```sh
    nix build --no-link .#checks.x86_64-linux.niri
    ```

3. Build and activate the system. Save your work and sign out. Select **Niri** in the SDDM session menu. To switch back, sign out and select **Hyprland**.

Home Manager installs the bindings, Waybar theme and session tools. The initial profile uses Kitty, Rofi, Firefox and Nautilus. Niri chooses the connected outputs automatically. Run `niri msg outputs` in the session to see their names.

## Shortcuts

| Shortcut | Action |
| --- | --- |
| Super + Return / Space | Start Kitty / open Rofi |
| Super + W / E | Open Firefox / Nautilus |
| Super + Left / Right | Focus a column |
| Super + Up / Down | Focus a window in this column |
| Add Shift to an arrow shortcut | Move the column or window |
| Super + Page Up / Page Down | Switch workspace |
| Add Shift to a workspace shortcut | Send the column to that workspace |
| Super + O / C / R | Overview / center column / cycle width |
| Super + F / Super + Shift + F | Maximize column / fullscreen |
| Super + V / Q | Toggle floating / close the focused window |
| Super + S / Super + Shift + S | Capture the screen / select an area |
| Super + L | Lock with swaylock |
| Super + Shift + / | Show the shortcut overlay |
| Super + Shift + E | Request logout |

## Customize one session

Edit `modules/home/linux/desktops/niri/config.kdl` for bindings, layout and startup commands. The adjacent `default.nix` defines the Waybar modules and `waybar.css` controls their appearance. After a rebuild, sign out and back in to restart the session tools. Swayidle runs the lock command after five minutes or before sleep.

For a single desktop, put one override inside the Linux host's existing `config` block. To keep only Niri, use the following setting.

```nix
custom.desktops.hyprland.enable = false;
```

To keep only Hyprland, use `custom.desktops.niri.enable = false;` instead. Leave at least one login session enabled. Remove the override to restore both. See the [architecture map](architecture.md) for the defaults.

## Troubleshooting

- **No Niri entry** — Check `nix eval .#nixosConfigurations.the-world-engine.config.programs.niri.enable`. Rebuild the system after changing its session list.
- **No custom shortcuts** — Confirm Home Manager is enabled and run `niri validate` as your user. If the file conflicts with an existing config, preserve the old file before trying again.
- **An X11 app will not open** — Check `command -v xwayland-satellite`. The system module installs it for Niri to start on demand.
