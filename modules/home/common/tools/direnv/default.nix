{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.direnv";
  description = "Load project environments with direnv and nix-direnv after approval.";
  settings = {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableFishIntegration = true;
      enableBashIntegration = true;
      enableZshIntegration = true;

      stdlib = ''
        # for python projects using poetry
        setup_poetry_environment() {
          if [[ ! -f pyproject.toml ]]; then
            log_error 'No pyproject.toml found.  Use `poetry new` or `poetry init` to create one first.'
            return 2
          fi

          local venv
          venv=$(poetry env info --path) || return 1
          [[ -d "$venv/bin" ]] || return 1
          export VIRTUAL_ENV="$venv"
          export POETRY_ACTIVE=1
          PATH_add "$venv/bin"
        }
      '';
    };
  };
}
