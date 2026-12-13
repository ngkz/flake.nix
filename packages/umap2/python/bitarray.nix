# bitarray 1.5.3 - vendored from nixos-20.09 (python2-compatible)
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "bitarray";
  version = "1.5.3";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-VnYx/JIrHCxSjDdnlfGNzAYE0YcC4Li1Do418EdCFKU=";
  };

  meta = {
    description = "Efficient arrays of booleans";
    homepage = "https://github.com/ilanschnell/bitarray";
    changelog = "https://github.com/ilanschnell/bitarray/blob/master/CHANGE_LOG";
    license = lib.licenses.psfl;
  };
}
