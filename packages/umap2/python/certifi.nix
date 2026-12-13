# certifi 2020.6.20 - vendored from nixos-20.09 (python2-compatible CA bundle)
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "certifi";
  version = "2020.6.20";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-WTBZWBdJbdIbuNw12tCQ8cLNCt+vISBL9nMspdjuNNM=";
  };

  pythonImportsCheck = [ "certifi" ];

  dontUseSetuptoolsCheck = true;

  meta = {
    homepage = "https://certifi.io/";
    description = "Python package for providing Mozilla's CA Bundle";
    license = lib.licenses.isc;
  };
}
