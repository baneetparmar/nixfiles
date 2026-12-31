#| The gaming preset supplies the base, desktop and games suites. The host
#| overrides the kernel with CachyOS. Check the disk, GPU and monitor before
#| reusing this profile on another computer.
{
  lib,
  pkgs,
  config,
  inputs,
  globals,
  ...
}:

{
  imports = [
    ./sops.nix
    ./disko.nix
    ./hardware-configuration.nix

    ../../../../modules/system/import.nix
    inputs.nur.modules.nixos.default

    # required for using chaotic-nyx on stable channel
    inputs.chaotic.nixosModules.nyx-cache
    inputs.chaotic.nixosModules.nyx-overlay
    inputs.chaotic.nixosModules.nyx-registry
  ];

  # features.nix selects the presets for this machine. Override any one
  # of their defaults here, for example custom.desktops.niri.enable = false.
  config = {
    boot = {
      loader.grub = {
        theme = "${pkgs.space-isolation-grub-theme}";
        splashImage = "${pkgs.space-isolation-grub-theme}/background.jpg";
      };
    };

    services.xserver.enable = true;
    programs.xwayland.enable = true;

    boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos;

    # Keep the module tree in sync with the forced kernel above. The shared
    # boot module selects Zen. See https://github.com/chaotic-cx/nyx/issues/1158
    system.modulesTree = [ (lib.getOutput "modules" pkgs.linuxPackages_cachyos.kernel) ];

    services.xserver.videoDrivers = [ "amdgpu" ];

    security.polkit.enable = true;
    security.sudo.wheelNeedsPassword = true;

    fonts.fontconfig = {
      subpixel = {
        rgba = "rgb";
        lcdfilter = "light";
      };
      hinting = {
        enable = true;
        autohint = true;
      };
      defaultFonts = {
        serif = [ "Noto Serif" ];
        sansSerif = [ "Noto Sans" ];
        monospace = [ "Fantasque Sans Mono" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    environment.systemPackages = with pkgs; [
      vulkan-hdr-layer-kwin6
      where-is-my-sddm-theme
      gtk3
    ];

    # Point GTK applications at the schemas installed with this GTK build.
    environment.variables.GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    system.stateVersion = globals.stateVersion;
  };

}
