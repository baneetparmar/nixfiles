# Only explicit documentation reaches the public metadata. Never scan for
# comment markers inside shell fragments, quoted strings or runtime values.
{ lib }:
let
  header = lines:
    if lines == [ ] || !(lib.hasPrefix "#| " (builtins.head lines)) then [ ]
    else [ (lib.removePrefix "#| " (builtins.head lines)) ] ++ header (builtins.tail lines);
in
{
  # The first unmarked line ends the public header, even if it is blank.
  note = text: lib.concatStringsSep " " (header (lib.splitString "\n" text));

  # Read backwards from the declaration. A detached comment could belong to
  # a different helper, so stop the build if there is any code in between.
  docBlock = { text, file, line, name }:
    let
      prefix = lib.concatStringsSep "\n" (lib.take (line - 1) (lib.splitString "\n" text));
      chunks = lib.splitString "/**" prefix;
      block = lib.trim (lib.last chunks);
      content = lib.trim (lib.removeSuffix "*/" block);
      valid = builtins.length chunks > 1 && lib.hasSuffix "*/" block
        && content != "" && !(lib.hasInfix "*/" content);
    in
    assert lib.assertMsg valid "Write a /** ... */ docblock directly above lib.custom.${name} in ${file}";
    content;
}
