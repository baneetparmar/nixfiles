#| The desktop adds Wayland applications to the shared command-line profile.
#| Both sessions use Kitty, Rofi and the same GTK and Qt appearance.
{ lib, pkgs, inputs, namespace, ... }:
{
  imports = [
    ../common.nix
    inputs.nur.modules.homeManager.default
  ];

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    GDK_BACKEND = "wayland,x11,*";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
  };

  systemd.user.startServices = "sd-switch";
  ${namespace} = with lib.${namespace}; {
    apps = {
      kitty = enabled;
      mpv = enabled;
      obs = enabled;
      rofi = enabled;
      spicetify = enabled;
    };
    desktops.theme = enabled;
  };

  home.packages = with pkgs; [
    lf
    grex
    clipse
    bandwhich
    pinentry-curses

    qview # image viewer
    zathura # ebook reader

    krabby

    (appimage-run.override { extraPkgs = p: [ p.libsecret ]; })

    nwg-look
    libadwaita
    nautilus
    file-roller
    gnome-tweaks
    accountsservice
    libgnome-keyring

    stremio-linux-shell
    alsa-oss
    google-chrome

    vesktop
    qbittorrent

    unstable.rquickshare
    unstable.signal-desktop

    freedownload-manager
    nur.repos.hexadecimalDinosaur.jetbrains-fleet
  ];
}
