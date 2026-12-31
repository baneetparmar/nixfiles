#| The up shortcut prepares the next Linux boot or switches macOS immediately.
#| The dup shortcut also updates the lock file. Review the resulting diff.
{ lib, config, namespace, pkgs, ... }@args:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.fish";
  default = true;
  description = "Configure Fish with up and dup for nh and ds for development templates. The system user setting prompt-init controls the greeting.";
  settings = {
    programs.fish = {
      enable = true;
      shellAliases = {
        up = lib.${namespace}.forPlatform pkgs {
          linux = "nh os boot";
          darwin = "nh darwin switch";
        };
        dup = lib.${namespace}.forPlatform pkgs {
          linux = "nh os boot -u";
          darwin = "nh darwin switch -u";
        };
        ls = "lsd";
      };
      shellAbbrs = {
        ds = "devshell";
      };

      functions = {
        # Linux sets prompt-init in the system base suite. Darwin omits this
        # setting and uses the fallback, so its greeting stays enabled.
        fish_greeting =
          if args.osConfig.${namespace}.user.prompt-init or true then
            "${pkgs.krabby}/bin/krabby random --no-title"
          else
            "return 0";
        gitignore = "curl -sL https://www.gitignore.io/api/$argv";
        devshell = ''
          switch "$argv[1]"
              case -c create
                  if test (count $argv) -ne 2; or not string match -rq '^[a-z0-9-]+$' -- "$argv[2]"
                      echo "Usage: ds create <template>" >&2
                      return 2
                  end
                  for file in flake.nix flake.lock .envrc
                      if test -e "$file"; or test -L "$file"
                          echo "Already present: $file. Use a new directory." >&2
                          return 1
                      end
                  end
                  set -l url "https://flakehub.com/f/the-nix-way/dev-templates/*#$argv[2]"
                  nix flake init --template "$url"; or return 1
                  if type -q direnv
                      if not test -e .envrc; and not test -L .envrc
                          echo 'use flake' >? .envrc; or return 1
                      end
                      echo "Review flake.nix and .envrc, then run direnv allow."
                  else
                      echo "Review flake.nix, then run nix develop."
                  end
              case -d destroy disable
                  if test -f .envrc; and type -q direnv
                      direnv deny .; or return 1
                  end
                  echo "Project files kept. Exit any active nix develop shell manually."
              case -l list
                  echo "Available templates:"
                  echo "bun c-cpp clojure cue dhall elixir elm"
                  echo "empty gleam go hashi haskell haxe java"
                  echo "jupyter kotlin latex lean4 nickel nim"
                  echo "nix node ocaml odin opa php platformio"
                  echo "protobuf pulumi purescript python r ruby"
                  echo "rust scala shell swi-prolog swift typst vlang zig"
              case '*'
                  echo "Usage: devshell [create|disable|list] <template>"
                  echo "-c / create    - setup environment"
                  echo "-d / disable   - disable direnv and keep project files"
                  echo "-l / list      - show templates"
                  echo "Short: ds -c python"
              end
        '';
      };
    };
  };
}
