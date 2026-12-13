# requests 2.24.0 - vendored from nixos-20.09 (last python2-compatible line)
{
  lib,
  buildPythonPackage,
  fetchPypi,
  urllib3,
  idna,
  chardet,
  certifi,
}:

buildPythonPackage rec {
  pname = "requests";
  version = "2.24.0";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-s1WaEx23LDPulpSAhA//S7bdER3n3SfI7h+CD08AIxs=";
  };

  propagatedBuildInputs = [
    urllib3
    idna
    chardet
    certifi
  ];

  # tests require networking
  doCheck = false;

  meta = {
    description = "An Apache2 licensed HTTP library, written in Python, for human beings";
    homepage = "http://docs.python-requests.org/en/latest/";
    license = lib.licenses.asl20;
  };
}
