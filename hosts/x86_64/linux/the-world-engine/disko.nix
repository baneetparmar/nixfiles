{ inputs, ... }:
{
  imports = [ inputs.disko.nixosModules.disko ];
  # Formatting this layout replaces the partition table on the selected disk.
  # Verify the device on the target machine first. GRUB expects the EFI
  # partition at /boot. The remaining space goes to the ext4 root filesystem.
  disko.devices = {
    disk = {
      nvme0n1 = {
        device = "/dev/nvme0n1";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "2048M";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };
}
