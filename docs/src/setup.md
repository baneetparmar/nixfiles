# First build

Start in the updated `dev` checkout with Git and Nix installed. Enable the Nix features `nix-command` and `flakes`. The Fish shortcuts assume your checkout lives at `~/.nixfiles`.

## 1. Check the flake

Stage any new files first so Nix sees them. An extracted ZIP also works for local builds outside a Git repository.

```sh
nix flake show --no-write-lock-file
nix flake check --no-build --no-write-lock-file
```

The second command evaluates the outputs without building the checks. Both commands may fetch inputs. To run the library checks and build the guide, use the following command.

```sh
nix flake check --no-write-lock-file
```

## 2. Pick a target

- [NixOS desktop](linux.md) uses the Linux package pin and gaming suite.
- [Intel Mac](mac.md) uses the separate Darwin pin.
- [New machine](modules.md) explains the folder structure and how to choose a profile.

## 3. Confirm access

Check the [account and SOPS setup](access.md) before switching. A successful build cannot tell you whether a password works, the disk layout matches, or the machine can decrypt a key.
