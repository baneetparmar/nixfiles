## 01　Prepare your checkout

Start with Git, Nix and the `nix-command` and `flakes` features enabled. For macOS, install nix-darwin first. If you already have a checkout, skip the clone and enter its directory. The Fish shortcuts expect this location.

```sh
git clone https://github.com/baneetparmar/nixfiles.git ~/.nixfiles
cd ~/.nixfiles
nix flake show --no-write-lock-file
nix flake check --no-build --no-write-lock-file
```

Review the [host layout](#layout) and [set up SOPS](#sops) before activation. Adapt the user, Git identity and hardware settings if you are using your own machine. Stage any new files so the flake can see them. Keep the existing state versions when updating inputs.

## 02　Choose one host

### NixOS · the-world-engine

This profile assumes an AMD GPU and the CachyOS kernel. Check the monitor named `DP-2` in Hyprland and Gamescope. The Linux account is `shadow`. Verify its password and keep a recovery login open. Sudo requires authentication and no initial password is provided.

> The Disko layout targets `/dev/nvme0n1`. Formatting it can erase the disk. The following commands build and test an existing system without partitioning it.

```sh
nix build --no-link .#nixosConfigurations.the-world-engine.config.system.build.toplevel
sudo nixos-rebuild test --flake .#the-world-engine
```

Check login, sudo, audio and networking before making the change persistent.

```sh
sudo nixos-rebuild switch --flake .#the-world-engine
```

Sign out and choose **Hyprland** or **Niri** in SDDM. Back up an existing Niri configuration before Home Manager takes ownership. Hyprland expects a separate Ax-Shell checkout at `~/.config/Ax-Shell`. In Niri, Super + Return opens Kitty, Super + Space opens Rofi and Super + O shows the overview.

### Intel Mac · spirit-of-eternity

Run the checks below. The target expects `x86_64` and an existing account named `baneetparmar` with UID `501`. If either value differs, adapt the host first. Apple Silicon needs an additional target.

```sh
uname -m
id -u baneetparmar
nix build --no-link .#darwinConfigurations.spirit-of-eternity.system
```

After the build succeeds and the age identity is installed, activate the Mac profile.

```sh
sudo darwin-rebuild switch --flake .#spirit-of-eternity
```

## 03　Recover a previous generation

On Linux, select a known working generation at the GRUB menu or run `sudo nixos-rebuild switch --rollback`. On the Mac use `sudo darwin-rebuild --rollback`. Restore the working Git revision before rebuilding. Rollback does not restore personal files, passwords or keys.
