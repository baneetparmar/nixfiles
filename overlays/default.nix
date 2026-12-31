#| The additions overlay exposes the local packages to both systems.
#| Use pkgs.unstable only for packages that need the separate unstable input.
{ inputs, ... }:
{
  # Expose packages/default.nix as pkgs.<name>. Read platform information
  # from prev to avoid asking this overlay to evaluate itself.
  additions = final: prev: import ../packages {
    pkgs = final;
    inherit (prev) lib;
    inherit (prev.stdenv) hostPlatform;
  };

  modifications = final: prev: {
  };

  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
  nur = inputs.nur.overlays.default;

  nix-vscode-extensions = inputs.nix-vscode-extensions.overlays.default;
}
