{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "system.time";
  description = "Set the time zone to Asia/Kolkata and use local hardware clock time.";
  settings = {
    time = {
      timeZone = "Asia/Kolkata";
      hardwareClockInLocalTime = true; # fix windows time de-sync
    };
  };
}
