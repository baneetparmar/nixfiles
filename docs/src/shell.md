# Shell and shortcuts

## Project shell

```sh
nix develop
```

The shell provides Nix, Git, Home Manager, Python, nixfmt, age, SOPS and related tools. For a legacy shell, `nix-shell -A default` follows the same platform-specific lockfile input. Run `nix fmt` at the project root and review the diff before committing.

## Fish commands

| Command | Effect |
| --- | --- |
| `up` | Stage Linux for the next boot or switch macOS now. |
| `dup` | Update flake inputs before the same action. Review the lockfile afterwards. |
| `ds list` | List development templates. |
| `ds create python` | Set up a Python template in a fresh directory. |
| `ds disable` | Revoke direnv permission. The old `ds destroy` alias also keeps your files. |

Inspect the generated flake and `.envrc` before running `direnv allow`. To leave a running `nix develop` session, type `exit`.

## Startup

The Linux base suite sets `custom.user.prompt-init = false`. Fish skips the Krabby greeting on that host, avoiding a separate process at each interactive shell startup. To bring it back, change the setting in the Linux base suite.
