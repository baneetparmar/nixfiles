#| Packages: nix-ld libGL gtk2
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "misc.nix-ld";
  description = "Run dynamically linked Linux binaries with nix-ld.";
  settings = {

    programs.nix-ld.enable = true;
    # Shared runtime dependencies for AppImages and JetBrains tools.
    programs.nix-ld.libraries = with pkgs; [
      desktop-file-utils
      libxcomposite
      libxtst
      libxrandr
      libxext
      libx11
      libxfixes
      libGL
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-ugly
      gst_all_1.gst-plugins-base
      libdrm
      xkeyboard-config
      libpciaccess
      glib
      gtk2
      gdk-pixbuf
      libxinerama
      libxdamage
      libxcursor
      libxrender
      libxscrnsaver
      libxxf86vm
      libxi
      libsm
      libice
      freetype
      curlWithGnuTls
      nspr
      nss
      fontconfig
      cairo
      pango
      expat
      dbus
      cups
      libcap
      SDL2
      libusb1
      udev
      dbus-glib
      atk
      at-spi2-atk
      libudev0-shim
      libxt
      libxmu
      libxcb
      libxcb-util
      libxcb-wm
      libxcb-image
      libxcb-keysyms
      libxcb-render-util
      libGLU
      libuuid
      libogg
      libvorbis
      SDL
      SDL2_image
      glew_1_10
      libidn
      tbb
      wayland
      mesa
      libxkbcommon
      vulkan-loader
      flac
      freeglut
      libjpeg
      libpng12
      libpulseaudio
      libsamplerate
      libmikmod
      libthai
      libtheora
      libtiff
      pixman
      speex
      SDL_image
      SDL_ttf
      SDL_mixer
      SDL2_ttf
      SDL2_mixer
      libappindicator-gtk2
      libcaca
      libcanberra
      libgcrypt
      libvpx
      librsvg
      libxft
      libvdpau
      alsa-lib
      harfbuzz
      e2fsprogs
      libgpg-error
      keyutils.lib
      libjack2
      fribidi
      p11-kit
      gmp
      libtool.lib # for Synfigstudio
      libxshmfence # for apple-music-electron
      at-spi2-core
      pciutils # for FreeCAD
      pipewire # immersed-vr wayland support
      fuse
      fuse3
      icu
      libclang.lib
      libdbusmenu
      libxcrypt-legacy
      python3
      gtk3
      libgbm
    ];
  };
}
