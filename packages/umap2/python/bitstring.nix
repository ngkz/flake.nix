# bitstring 3.1.5 - vendored from nixos-20.09 (python2-compatible)
{
  lib,
  buildPythonPackage,
  fetchPypi,
  bitarray,
}:

buildPythonPackage rec {
  pname = "bitstring";
  version = "3.1.5";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-wWOob87zd8MUaQBRiF2GtHQZ4+F3CZDCEuFnI8HAj6o=";
    extension = "zip";
  };

  propagatedBuildInputs = [ bitarray ];

  meta = {
    description = "Module for binary data manipulation";
    homepage = "https://github.com/scott-griffiths/bitstring";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
