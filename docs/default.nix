# Render only approved metadata and presentation files, outside the host closure.
{ pkgs, options, source }:
let
  python = pkgs.python3.withPackages (ps: [ ps.markdown ]);
in
pkgs.runCommand "nixfiles-docs" { nativeBuildInputs = [ python ]; } ''
  export PYTHONPATH="${./generator}''${PYTHONPATH:+:$PYTHONPATH}"
  python ${./build.py} ${options} ${source} "$out" --source ${./src}
  python ${../tests/docs.py} "$out" ${options} ${source}
''
