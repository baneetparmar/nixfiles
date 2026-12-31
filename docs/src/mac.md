<div class="kicker">nix-darwin · x86_64-darwin</div>

# spirit-of-eternity

This profile uses the separate Darwin 26.05 pin for Intel Macs. Start from a Mac with Nix and nix-darwin installed. The existing macOS account must match the configured username and UID. The module does not create it.

## Confirm the account

```sh
uname -m
id -u baneetparmar
```

Expect `x86_64` and `501`. Review [the key location and existing user configuration](access.md).

## Build and switch

```sh
nix build --no-link .#darwinConfigurations.spirit-of-eternity.system
```

After a successful build, activate the configuration from the same checkout.

```sh
sudo darwin-rebuild switch --flake .#spirit-of-eternity
```

## Adapting to Apple Silicon

Create an `aarch64/darwin` host and add `aarch64-darwin` to `supportedSystems` in the flake. Review architecture-specific packages and any overrides before activating. The reference currently covers the two Intel targets.
