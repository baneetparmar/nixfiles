#| Both home profiles inherit this baseline. Override one tool in a profile
#| with a normal enable assignment. The shell and nh both use the checkout
#| path defined here, so a move only requires one edit.
{ lib, pkgs, system, namespace, username, globals, ... }:
let
  inherit (lib.${namespace}) homeDir featureDefaults;
  directory = homeDir system username;
  checkout = "${directory}/.nixfiles";
in
{
  imports = [ ../modules/home/import.nix ];

  home = {
    username = lib.mkForce username;
    homeDirectory = lib.mkForce directory;
    stateVersion = globals.stateVersion;
    sessionVariables.FLAKE = lib.mkDefault checkout;
    sessionPath = [ "$HOME/.local/bin/" "$HOME/.cargo/bin/" ];
    packages = with pkgs; [ ripgrep fd sd wget ncdu lsd btop glow ];
  };

  programs.home-manager.enable = true;
  # nh itself defines session variables. Reading FLAKE to configure nh
  # would create a dependency cycle, so share the input path directly.
  programs.nh.flake = lib.mkDefault checkout;

  ${namespace} = featureDefaults [
    "services.ssh"
    "dev.core"
    "tools.aria"
    "tools.bat"
    "tools.direnv"
    "tools.fish"
    "tools.fzf"
    "tools.gh"
    "tools.git"
    "tools.gpg"
    "tools.nh"
    "tools.starship"
    "tools.tealdeer"
    "tools.ytdlp"
    "tools.zoxide"
  ];
}
