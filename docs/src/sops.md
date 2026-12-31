## 01　Choose the machine identity

The shared module reads `modules/system/common/secrets/secrets.yaml`. The file contains encrypted values. An age public recipient in `.sops.yaml` controls who can open new or rekeyed files. Each machine needs a matching private identity.

| System | Root-owned identity · mode 0600 |
|---|---|
| NixOS | `/var/lib/sops-nix/keys.txt` |
| macOS | `/etc/sops/age/keys.txt` |

If the host already has an authorized identity, skip key creation. Never overwrite an existing identity. The current recipient differs from the original `bellion` configuration.

### New machine only

Run `nix develop` from the repository root to get age and SOPS. Set the path for your system in a Bash shell. Use the Mac path above instead on macOS.

```sh
key=/var/lib/sops-nix/keys.txt
sudo install -d -m 0700 "$(dirname "$key")"
sudo sh -c 'test ! -e "$1" && umask 077 && exec "$2" -o "$1"' sh "$key" "$(command -v age-keygen)"
sudo "$(command -v age-keygen)" -y "$key"
```

The last command prints the public recipient. Keep a secure backup of the private identity outside the checkout.

## 02　Authorize the recipient

On a machine that can already decrypt the file, add the public recipient to the matching age group in `.sops.yaml`. Retain the working recipients until the new machine is verified. Run this with the authorized identity available to SOPS.

```sh
sops updatekeys modules/system/common/secrets/secrets.yaml
git diff --stat -- .sops.yaml modules/system/common/secrets/secrets.yaml
```

Review and transfer both updated files to the new checkout. A new key cannot unlock existing ciphertext on its own. If you have no authorized identity, ask a current key holder to add the recipient or provision your own encrypted values with matching names.

## 03　Test before activation

In the same Bash shell on the target, confirm that the selected key can decrypt the updated file without displaying the plaintext.

```sh
sudo env SOPS_AGE_KEY_FILE="$key" "$(command -v sops)" --decrypt modules/system/common/secrets/secrets.yaml >/dev/null
```

Proceed with [installation](#install) only after a successful exit. Check for an existing user `nix.conf` before switching.

## 04　Follow the runtime files

- **System** · The SOPS module creates runtime files with the configured account as owner. Private keys use mode `0400`. Public keys use `0444`.
- **SSH** · The system and Home Manager share `modules/ssh-identities.nix`. Each SSH link points outside the Nix store to a file under `/run/secrets`.
- **Git** · Home Manager imports the signing pair when the GPG public key is present. The Git author is set separately.
- **Nix** · A user-only template supplies the GitHub token to the user's Nix configuration. Rotate any token previously exposed to other users.

Never put secret values in option descriptions, package examples, helper comments or source notes. The public guide includes those fields.
