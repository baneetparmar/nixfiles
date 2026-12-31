# Accounts and secrets

!!! warning "Before switching Linux"
    Confirm that the wheel user has a working password. Keep a recovery session open while testing. Sudo requires authentication and there is no shared initial password. Rebuilding preserves an existing password.

## Linux login

If you used the old default password, change it with `passwd` as the account owner. For a fresh install using the standard mount point, run this from a root installer shell after installation and before rebooting.

```sh
nixos-enter --root /mnt -c 'passwd shadow'
```

Replace the account name if you adapted the profile. Keep a separate recovery login available.

## SOPS and age

Store the matching identity outside Git in a root-owned file with mode `0600`.

| Host | Private key location |
| --- | --- |
| NixOS | `/var/lib/sops-nix/keys.txt` |
| macOS | `/etc/sops/age/keys.txt` |

Verify the recipients in `.sops.yaml`. An authorized identity must add a new recipient and re-encrypt the data before a new key can open existing secrets.

Edit the encrypted file on a trusted machine with an authorized key.

```sh
nix develop
sops modules/system/common/secrets/secrets.yaml
```

## GitHub access

Home Manager includes a user-owned file with permissions `0400` in the user's Nix configuration. Check for an existing user `nix.conf` before activation. The Nix daemon does not read that token, so root-only commands may encounter GitHub rate limits.

Rotate a token if you deployed it with world-readable permissions. Keep private data out of option names, descriptions, examples and guides. They appear on the public site.
