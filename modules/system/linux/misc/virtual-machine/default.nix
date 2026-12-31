{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "misc.virtual-machine";
  description = "Start libvirt with QEMU and USB redirection, install Virt Manager and add the configured user to libvirtd.";
  settings = {
    programs.dconf.enable = true;
    users.users.${config.${namespace}.user.name}.extraGroups = [ "libvirtd" ];
    environment.systemPackages = with pkgs; [
      virt-manager
      virt-viewer
      spice
      spice-gtk
      spice-protocol
      win-virtio
      win-spice
      adwaita-icon-theme
    ];
    virtualisation = {
      libvirtd = {
        enable = true;
        qemu = {
          swtpm.enable = true;
        };
      };
      spiceUSBRedirection.enable = true;
    };
    services.spice-vdagentd.enable = true;
  };
}
