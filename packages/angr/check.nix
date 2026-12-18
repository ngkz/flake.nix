# Functional check for pkgs.ngkz.angr: solve a crackme by symbolic execution.
#
# Needed in addition to pythonImportsCheck: angr imports cleanly even when its
# vendored Rust solver bridge (native/clarirs-z3) links an incompatible libz3, in
# which case reading any solution back from a solver model fails and angr can no
# longer report results.
#
# It also drives the nanobind native modules (pyvex._pyvex, angr.unicornlib),
# which build against the nixpkgs nanobind 2.x instead of the 3.x upstream pins.
{ pkgs, angr }:
let
  python = pkgs.python3.withPackages (ps: [
    angr
    pkgs.python3Packages.unicorn
  ]);
in
pkgs.runCommandCC "angr-check"
  {
    nativeBuildInputs = [ python ];
  }
  ''
    export HOME=$TMPDIR
    cc -O1 -no-pie -o crackme ${./test/crackme.c}
    cp ${./test/test_angr.py} test_angr.py
    python test_angr.py
    cp ${./test/test_native.py} test_native.py
    python test_native.py
    touch $out
  ''
