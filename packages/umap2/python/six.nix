# six 1.15.0 - vendored from nixos-20.09 (python2-compatible)
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "six";
  version = "1.15.0";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-MGOcA1zbI1NM1Kot1Sw79I8G5fSpQVCci6/YzhEIAlk=";
  };

  # prevent infinite recursion with pytest
  doCheck = false;

  meta = {
    description = "A Python 2 and 3 compatibility library";
    homepage = "https://pypi.python.org/pypi/six/";
    license = lib.licenses.mit;
  };
}
