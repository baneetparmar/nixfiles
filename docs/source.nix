# Only explicitly public comments and host selections cross this boundary.
# Do not pass the whole checkout, runtime config or secret files to the renderer.
{ lib, custom, hosts, root ? ../. }:
let
  entries = dir:
    let contents = builtins.readDir (root + "/${dir}");
    in lib.concatMap (name:
      let relative = "${dir}/${name}";
      in if contents.${name} == "directory" then entries relative
         else lib.optional (contents.${name} == "regular" && lib.hasSuffix ".nix" name) relative
    ) (builtins.attrNames contents);

  files = [ "flake.nix" "shell.nix" ] ++ lib.concatMap entries [
    "home" "hosts" "modules" "packages" "overlays"
  ];

  comments = import ./comments.nix { inherit lib; };
  note = file: comments.note (builtins.readFile (root + "/${file}"));

  # Use the position of the actual exported attribute to find its comment.
  helper = name:
    let
      pos = builtins.unsafeGetAttrPos name custom;
      file = "lib/" + builtins.baseNameOf pos.file;
    in
    {
      inherit file;
      inherit (pos) line;
      text = comments.docBlock {
        inherit name file;
        inherit (pos) line;
        text = builtins.readFile (root + "/${file}");
      };
    };
in
{
  notes = lib.filterAttrs (_: body: body != "") (lib.genAttrs files note);
  helpers = lib.genAttrs (builtins.attrNames custom) helper;
  hosts = map (host: {
    inherit (host) hostname os system features;
    source = "hosts/${host.arch}/${host.os}/${host.hostname}/default.nix";
  }) hosts;
}
