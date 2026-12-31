#| Packages: networkmanager
{ lib, config, namespace, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.network-manager";
  description = "Use NetworkManager with systemd-resolved, DNSSEC and DNS over TLS. Enable the firewall by default.";
  settings = {
    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSSEC = true;
        Domains = [ "~." ];
        DNSOverTLS = true;
        LLMNR = true;
        MulticastDNS = "resolve";
      };
    };

    networking = {
      networkmanager.enable = true;
      networkmanager.dns = "systemd-resolved";

      nameservers = [
        "1.1.1.1#one.one.one.one"
        "1.0.0.1#one.one.one.one"
        "2606:4700:4700::1111#one.one.one.one"
        "2606:4700:4700::1001#one.one.one.one"
      ];
      firewall.enable = lib.mkDefault true;
    };
  };
}
