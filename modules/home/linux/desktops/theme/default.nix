{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "desktops.theme";
  description = "Apply desktop fonts, cursors and GTK and Qt themes.";
  settings = {
    home.packages = with pkgs; [
      qt6.qtwayland
      libsForQt5.qt5.qtwayland
      libsForQt5.qtstyleplugin-kvantum
      kdePackages.qtstyleplugin-kvantum

      phinger-cursors
      fluent-gtk-theme

      fira-sans
      nerd-fonts.fira-code
      fantasque-sans-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
    fonts.fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Noto Sans" ];
        serif = [ "Noto Serif" ];
        monospace = [ "Fantasque Sans Mono" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    home.pointerCursor = {
      enable = true;
      name = "phinger-cursors-dark";
      size = 24;
      package = pkgs.phinger-cursors;
      x11.enable = true;
      x11.defaultCursor = "phinger-cursors-dark";
    };

    qt = {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "kvantum";
    };

    gtk = {
      gtk4.theme = config.gtk.theme;
      enable = true;
      theme = {
        name = "fluent-round-grey-Dark-compact";
        package = pkgs.fluent-gtk-theme.override {
          themeVariants = [ "grey" ];
          colorVariants = [ "dark" ];
          sizeVariants = [ "compact" ];
          tweaks = [
            "float"
            "round"
            "noborder"
          ];
        };
      };
      iconTheme = {
        package = pkgs.kora-icon-theme;
        name = "kora";
      };
      cursorTheme = {
        name = "phinger-cursors-dark";
        package = pkgs.phinger-cursors;
        size = 24;
      };
    };
  };
}
