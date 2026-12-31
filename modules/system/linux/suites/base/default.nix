{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "suites.base";
  description = "Set up the Linux account, boot, locale, hardware, networking and command-line tools.";
  enables = [
    "system.boot"
    "system.locale"
    "system.time"
    "system.xkb"
    "system.appimage"
    "system.fonts"
    "nix"
    "services.plymouth"
    "services.network-manager"
    "hardware.audio"
    "hardware.bluetooth"
    "hardware.graphics"
    "apps.neovim"
    "tools.git"
  ];
  settings.${namespace} = {
    apps.neovim.setDefaultEditor = lib.mkDefault true;
    # The user module owns the login and contact defaults. Keep machine
    # overrides in the host, alongside its hardware choices.
    user = {
      prompt-init = lib.mkDefault false;
      extraGroups = [ "video" "audio" "docker" "networkmanager" "gamemode" ];
    };
  };
}
