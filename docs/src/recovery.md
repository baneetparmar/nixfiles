# Updates and rollback

## Update one input

Start from a clean checkout. Keep system and Home Manager state versions unchanged during routine upgrades.

```sh
git status --short
nix flake update nixpkgs
git diff -- flake.lock
nix flake check --no-build --no-write-lock-file
```

Use `nixpkgs-darwin` for Mac package updates. Verify Intel support first. Build your [Linux](linux.md) or [Mac](mac.md) target before switching. If a fixed-output package such as Free Download Manager reports a hash mismatch, confirm the version and source before updating its hash.

## Undo a switch

On Linux, select a working generation from GRUB if necessary. From a working terminal, switch back with the following command.

```sh
sudo nixos-rebuild switch --rollback
```

On the Mac, select the previous nix-darwin generation.

```sh
sudo darwin-rebuild --rollback
```

Restore the last working Git revision before rebuilding. Rollback does not restore personal files, passwords or external keys. Older generations can restore more permissive security settings.
