{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "system.boot";
  description = "Use GRUB with EFI, clean temporary files on boot and select the Zen kernel. The gaming host overrides the kernel with CachyOS.";
  settings = {

    boot = {
      loader = {
        grub = {
          enable = true;
          device = "nodev";
          efiSupport = true;
          useOSProber = true;
        };
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = false;
      };

      tmp.cleanOnBoot = true;
      supportedFilesystems = [ "ntfs" ];
      # the-world-engine overrides this kernel and its module tree in the host file.
      kernelPackages = pkgs.linuxPackages_zen;
      consoleLogLevel = 0;
      kernelParams = [
        "quiet"
        "splash"
        "udev.log_level=0"
      ];
      initrd = {
        verbose = false;
        kernelModules = [ "amdgpu" ];
      };
      kernel.sysctl = {
        "vm.swappiness" = 180; # for better zram usage
      };
    };
  };
}
