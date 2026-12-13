# umap2 - USB Host Security Assessment Tool (python2)
#
# nixpkgs 26.11 removed Python 2 (python27 now throws). Build umap2 against
# the vendored cpython 2.7.18.12 + py2 dependency scope in ./python: the
# interpreter expression is copied from nixos-26.05, dependencies are pinned
# to their last python2-compatible releases (vendored from nixos-20.09, see
# ./python/*.nix).
{ pkgs }:
let
  py2 = import ./python { inherit pkgs; };

  kittyfuzzer = pkgs.callPackage ./kittyfuzzer.nix {
    buildPythonPackage = py2.mkPy2Package;
    setuptools = py2.setuptools;
    inherit (py2)
      bitstring
      docopt
      requests
      six
      ;
  };
in
pkgs.callPackage ./umap2.nix {
  buildPythonApplication = py2.mkPy2Package;
  setuptools = py2.setuptools;
  inherit kittyfuzzer;
  inherit (py2) docopt pyserial six;
}
