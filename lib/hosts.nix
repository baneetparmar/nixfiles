{ lib }:
{
  /**
    Read <arch>/<os>/<hostname>/default.nix under hostsDir. Ignore directories
    without an entry point. An optional features.nix lists the direct defaults
    used by both the host builder and the architecture diagram.

    For example, hosts/x86_64/linux/the-world-engine produces the system
    x86_64-linux and the host key the-world-engine.
  */
  discoverHosts =
    hostsDir:
    let
      childrenOf = dir:
        builtins.attrNames (lib.filterAttrs (_: kind: kind == "directory") (builtins.readDir dir));
      mkEntry = arch: os: hostname: {
        inherit arch os hostname;
        features =
          let file = hostsDir + "/${arch}/${os}/${hostname}/features.nix";
          in if builtins.pathExists file then import file else [ ];
        system = "${arch}-${os}";
        path = hostsDir + "/${arch}/${os}/${hostname}";
      };
    in
    builtins.concatMap (
      arch:
      builtins.concatMap (
        os:
        let
          entries = map (mkEntry arch os) (childrenOf (hostsDir + "/${arch}/${os}"));
        in
        builtins.filter (host: builtins.pathExists (host.path + "/default.nix")) entries
      ) (childrenOf (hostsDir + "/${arch}"))
    ) (childrenOf hostsDir);

  /** Index one OS by hostname. Two architectures cannot share a key on the same OS. */
  hostsByName = os: hosts:
    let
      grouped = lib.groupBy (host: host.hostname) (builtins.filter (host: host.os == os) hosts);
      duplicates = builtins.attrNames (lib.filterAttrs (_: xs: builtins.length xs > 1) grouped);
    in
    if duplicates == [ ] then
      lib.mapAttrs (_: builtins.head) grouped
    else
      throw "Duplicate ${os} host names: ${lib.concatStringsSep ", " duplicates}";

  /**
    Look up a builder by OS name. The flake supplies linux and darwin.
    An unsupported directory name is reported when its builder is requested.
  */
  selectBuilder =
    builders: os: builders.${os} or (throw "lib.custom.selectBuilder: no builder for os '${os}'");
}
