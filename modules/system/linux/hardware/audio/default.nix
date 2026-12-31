#| Packages: pavucontrol pulsemixer easyeffects
{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "hardware.audio";
  description = "Use PipeWire and WirePlumber for audio, including 32-bit ALSA support.";
  settings = {
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
      extraConfig.pipewire."10-clock"."context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.allowed-rates" = [ 44100 48000 88200 96000 192000 ];
        "default.clock.quantum" = 1024;
        "default.clock.min-quantum" = 32;
        "default.clock.max-quantum" = 2048;
        "default.clock.quantum-limit" = 8192;
      };
      extraConfig.client."10-resample"."stream.properties"."resample.quality" = 10;
    };

    environment.systemPackages = with pkgs; [
      pavucontrol
      pulsemixer
      easyeffects
    ];
  };
}
