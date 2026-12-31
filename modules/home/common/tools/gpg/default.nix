{ lib, config, namespace, pkgs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "tools.gpg";
  description = "Run the GPG agent and import the SOPS signing keys during activation when the public key file exists.";
  settings = {
    programs.gpg.enable = true;
    services.gpg-agent = {
      enable = true;
      pinentry.package = pkgs.pinentry-curses;
    };

    home.activation.importSopsGpgKeys =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -f /run/secrets/github.com/gpg/public ]; then
          ${pkgs.gnupg}/bin/gpg \
            --import \
            /run/secrets/github.com/gpg/public \
            /run/secrets/github.com/gpg/private
        fi
      '';
  };
}
