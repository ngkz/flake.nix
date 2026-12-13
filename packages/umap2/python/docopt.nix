# docopt 0.6.2 - vendored from nixos-20.09 (python2-compatible)
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "docopt";
  version = "0.6.2";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-SbOoJSgL1ms6qDWF71nEqMgvLIpSLb51SovI0IyFxJE=";
  };

  meta = {
    description = "Pythonic argument parser, that will make you smile";
    homepage = "http://docopt.org/";
    license = lib.licenses.mit;
  };
}
