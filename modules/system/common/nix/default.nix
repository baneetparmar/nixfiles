{ lib, config, namespace, pkgs, outputs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "nix";
  description = "Enable flakes, binary caches and the package overlays. Both home profiles share the resulting package set with the host.";
  settings = {
    nix = {
      settings = {
        connect-timeout = 5;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        cores = 0; # sets NIX_BUILD_CORES = no of cores in the system.
        auto-optimise-store = false;

        # When adding a cache, review its signing key and the URL together.
        substituters = [
          "https://cache.nixos.org"
          "https://devenv.cachix.org"
          "https://cosmic.cachix.org"
          "https://nix-gaming.cachix.org"
          "https://chaotic-nyx.cachix.org"
          "https://hyprland.cachix.org"
          "https://baneetparmar.cachix.org"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
          "cosmic.cachix.org-1:Dya9IyXD4xdBehWjrkPv6rtxpmMdRel02smYzA85dPE="
          "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
          "chaotic-nyx.cachix.org-1:HfnXSw4pj95iI/n17rIDy40agHj12WfF+Gqk6SonIT8="
          "baneetparmar.cachix.org-1:DRGYRQ9ZEV6XkMgjZt3owqYKB0JQigGLppGlgLQU6zg="
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        ];
      };
    };

    nixpkgs = {
      overlays = builtins.attrValues outputs.overlays;
      config = {
        allowUnfree = true;
      };
    };

    environment.systemPackages = with pkgs; [
      nurl
      nix-prefetch-scripts
    ];
  };
}
