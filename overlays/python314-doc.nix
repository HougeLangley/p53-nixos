# Local workaround for a nixpkgs regression (2026-12-26):
# python3.14-3.14.11-doc fails in Sphinx 9.2.0 with
#   FileNotFoundError: 'tools/static/search_scorer.js'
# Because NixOS `environment.extraOutputsToInstall` includes "doc", the
# system-path build pulls python314.doc and fails as a whole. Keep a
# placeholder doc output until the pinned nixpkgs contains the upstream fix.
final: prev:
let
  py = prev.python314;
in
{
  python314 = py // {
    doc = prev.runCommand "python3.14-doc-placeholder" { } ''
      mkdir -p "$out/share/doc/python3.14"
      printf '%s\n' "Python documentation omitted: local workaround for the nixpkgs Sphinx 9.2.0 build failure." > "$out/share/doc/python3.14/README"
    '';
  };
}
