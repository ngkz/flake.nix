# chardet 3.0.4 - vendored from nixos-20.09 (python2-compatible)
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "chardet";
  version = "3.0.4";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-hKuS7RxNTxaRbgWQa2t1psD7XbghzGXnDL1ko+Kl6q4=";
  };

  doCheck = false;

  meta = {
    homepage = "https://github.com/chardet/chardet";
    description = "Universal encoding detector";
    license = lib.licenses.lgpl2;
  };
}
