{
  # nix develop supplies pkgs. For nix-shell -A default, use the matching
  # Linux or Darwin revision from the same lock file.
  pkgs ?
    let
      lockFile = builtins.fromJSON (builtins.readFile ./flake.lock);
      root = lockFile.nodes.${lockFile.root}.inputs;
      isDarwin = builtins.match ".*-darwin" builtins.currentSystem != null;
      node = if isDarwin then root.nixpkgs-darwin else root.nixpkgs;
      lock = lockFile.nodes.${node}.locked;
      nixpkgs = fetchTarball {
        url = "https://github.com/${lock.owner}/${lock.repo}/archive/${lock.rev}.tar.gz";
        sha256 = lock.narHash;
      };
    in
    import nixpkgs { config.allowDeprecatedx86_64Darwin = isDarwin; },
  ...
}:
{
  default = pkgs.mkShell {
    NIX_CONFIG = "extra-experimental-features = nix-command flakes";
    packages = with pkgs; [
      nix
      home-manager
      git
      vim
      age
      ssh-to-age
      sops
      python3
      nixfmt
    ];
  };
}
