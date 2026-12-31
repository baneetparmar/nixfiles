#| Packages: libva intel-media-driver vulkan-tools
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "hardware.graphics";
  description = "Configure Intel video acceleration, AMD OpenCL and 32-bit graphics support.";
  settings = {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        libva
        libva-utils
        libva-vdpau-driver
        libvdpau-va-gl
        intel-media-driver
        intel-vaapi-driver # older but works better for Firefox & Chrome
        vpl-gpu-rt
      ];
      extraPackages32 = with pkgs.driversi686Linux; [
        intel-vaapi-driver
      ];
    };

    environment.variables = {
      AMD_VULKAN_ICD = "RADV"; # use mesa drivers instead of amdvlk.
    };

    environment.systemPackages = with pkgs; [
      vulkan-tools
    ];

    hardware.amdgpu.opencl.enable = true;
    hardware.amdgpu.initrd.enable = true;

    systemd.tmpfiles.rules = [ "L+    /opt/rocm/hip   -    -    -     -    ${pkgs.rocmPackages.clr}" ];

  };
}
