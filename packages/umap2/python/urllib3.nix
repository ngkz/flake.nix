# urllib3 1.25.10 - vendored from nixos-20.09 (python2-compatible)
# vendored without the optional TLS/SNI deps (cryptography, pyopenssl, ...),
# which no longer build for python2; requests only needs plain HTTPS via system
# CA bundle.
{
  lib,
  buildPythonPackage,
  fetchPypi,
}:

buildPythonPackage rec {
  pname = "urllib3";
  version = "1.25.10";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-kQVsFfpwdWaR25d1Z3K7Hrlnj6WF2RhPJFNLEA3GD0o=";
  };

  doCheck = false;

  meta = {
    description = "Powerful, sanity-friendly HTTP client for Python";
    homepage = "https://github.com/shazow/urllib3";
    license = lib.licenses.mit;
  };
}
