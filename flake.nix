#| Host directories select the system builder. Their features.nix files feed
#| both Nix and the architecture diagrams. The guide builds independently of
#| the system closures, so updating it does not activate either machine.
# Start in hosts/<arch>/<os>/<name>/default.nix to change one machine.
# Its system modules select a home/<user>/<name>.nix profile. See README.md
# for the two entry points and docs/src/modules.md for a worked example.
{
  description = "NixOS and nix-darwin hosts with Home Manager";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs-darwin.url = "github:nixos/nixpkgs?ref=nixpkgs-26.05-darwin";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    home-manager = {
      url = "github:nix-community/home-manager?ref=release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-gaming.url = "github:fufexan/nix-gaming";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    # Editor, wallpaper and desktop integrations.
    nix-neovim.url = "github:baneetparmar/nix-neovim";
    nix-neovim.inputs.nixpkgs.follows = "nixpkgs";
    wallpapers.url = "github:baneetparmar/walls-n-windows";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    hyprcursor-phinger.url = "github:Jappie3/hyprcursor-phinger";
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
    hyprland.url = "github:hyprwm/Hyprland?ref=v0.51.0";
    # Build the optional compositor plugin against the same Hyprland pin.
    hypr-darkwindow = {
      url = "github:micha4w/Hypr-DarkWindow";
      inputs.hyprland.follows = "hyprland";
    };
  };

  outputs =
    {
      self,
      systems,
      nixpkgs,
      treefmt-nix,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      inherit (nixpkgs) lib;

      # This list controls packages, apps, checks and shells. Host discovery
      # below reads the directory tree independently of this list.
      supportedSystems = [
        "x86_64-linux"
        "x86_64-darwin"
      ];

      forAllSystems = lib.genAttrs supportedSystems;

      # username is the Darwin fallback. The Linux user module defines its own default.
      # stateVersion controls compatibility for NixOS and both home profiles.
      # Keep it when refreshing flake.lock. Darwin has its own numeric version.
      globals = {
        username = "baneetparmar";
        stateVersion = "25.05";
      };
      # Modules use options.${namespace} for declarations, config.${namespace}
      # for evaluated values and lib.${namespace} for the helpers in ./lib.
      namespace = "custom";

      custom = import ./lib { inherit lib; };
      customLib = lib.extend (_: _: { ${namespace} = custom; });

      # Keep the Intel Mac on its Darwin pin. The flake's package outputs
      # also need Chrome for the Google Play Books launcher on Linux.
      # Share one lazy import per system across the shell, formatter, tests and docs.
      mkPackages = system:
        import (if custom.osFor system == "darwin" then inputs.nixpkgs-darwin else nixpkgs) {
          inherit system;
          config = {
            allowDeprecatedx86_64Darwin = system == "x86_64-darwin";
            allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
              "google-chrome"
              "google-play-books"
              "google-play-books.png"
              "fdm"
            ];
          };
        };
      packageSets = forAllSystems mkPackages;
      pkgsFor = system: packageSets.${system} or (mkPackages system);

      # nix build .#options-json exports declarations, including public examples.
      # nix build .#docs renders and checks them. nix run .#docs serves the result.
      optionData = import ./docs/options.nix {
        lib = customLib;
        inherit namespace globals;
      };

      builders = {
        linux = lib.nixosSystem;
        darwin = inputs.nix-darwin.lib.darwinSystem;
      };

      # The folder name is the flake output key. Overriding networking.hostName
      # changes the home profile lookup but leaves that key unchanged.
      hosts = custom.discoverHosts ./hosts;

      mkHost = { os, path, system, hostname, features, ... }:
        (custom.selectBuilder builders os) {
          inherit system;
          specialArgs = {
            inherit inputs outputs globals namespace system;
            lib = customLib;
          };
          modules = [
            path
            {
              networking.hostName = lib.mkDefault hostname;
              ${namespace} = custom.featureDefaults features;
            }
          ];
        };

      mkHostConfigs = os:
        lib.mapAttrs (_: mkHost) (custom.hostsByName os hosts);

      # Formatting also works on the platforms listed by the systems input.
      eachSystem = lib.genAttrs (import systems);
      treefmtEval = eachSystem (system: treefmt-nix.lib.evalModule (pkgsFor system) ./treefmt.nix);
    in
    {

      overlays = import ./overlays { inherit inputs outputs; };

      nixosConfigurations = mkHostConfigs "linux";
      darwinConfigurations = mkHostConfigs "darwin";

      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        import ./packages { inherit pkgs; } // {
          options-json = pkgs.writeText "nixfiles-options.json" (builtins.toJSON optionData);
          source-json = pkgs.writeText "nixfiles-source.json" (builtins.toJSON (import ./docs/source.nix {
            inherit lib custom hosts;
          }));
          docs = import ./docs {
            inherit pkgs;
            options = self.packages.${system}.options-json;
            source = self.packages.${system}.source-json;
          };
        }
      );

      apps = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          preview = pkgs.writeShellApplication {
            name = "nixfiles-guide";
            runtimeInputs = [ pkgs.python3 ];
            text = ''
              exec python3 -m http.server "''${1:-8000}" --bind 127.0.0.1 --directory ${self.packages.${system}.docs}
            '';
          };
        in
        {
          docs = {
            type = "app";
            program = lib.getExe preview;
            meta.description = "Preview the Nixfiles guide on localhost";
          };
        }
      );

      checks = forAllSystems (system:
        let
          pkgs = pkgsFor system;
        in
        {
          library = import ./tests/library.nix { inherit lib custom pkgs; };
          docs = self.packages.${system}.docs;
        } // lib.optionalAttrs pkgs.stdenv.isLinux {
          # Use the exact compositor selected by the Linux package pin.
          niri = pkgs.runCommand "validate-niri" { } ''
            ${lib.getExe pkgs.niri} validate --config ${./modules/home/linux/desktops/niri/config.kdl}
            touch "$out"
          '';
        }
      );

      formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);

      devShells = forAllSystems (
        system:
        import ./shell.nix {
          pkgs = pkgsFor system;
        }
      );
    };

}
