{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.passSecretService";
  description = "Provide org.freedesktop.secrets for applications that use the desktop Secret Service through pass.";
  settings = {
    services.passSecretService.enable = true;
  };
}
