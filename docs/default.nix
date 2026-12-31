# The flake passes options-json and source-json as files. Only the guide
# sources, build script and this metadata feed the renderer. The checks below
# run during nix build .#docs and before the Pages workflow can publish.
{ pkgs, options, source }:
let
  python = pkgs.python3.withPackages (ps: [ ps.mkdocs ps.mkdocs-material ]);
in
pkgs.runCommand "nixfiles-docs" { nativeBuildInputs = [ python ]; } ''
  export HOME="$TMPDIR" SOURCE_DATE_EPOCH=1704067200
  export PYTHONPATH="${./generator}''${PYTHONPATH:+:$PYTHONPATH}"
  python ${./build.py} ${options} ${source} "$out" --source ${./src} --config ${./mkdocs.yml}
  python ${../tests/docs.py} "$out" ${options} ${source}
''
