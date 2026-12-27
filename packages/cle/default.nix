# cle - CLE Loads Everything, a binary loader for angr
{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  archinfo,
  arpy,
  cart,
  cffi,
  minidump,
  pefile,
  pyelftools,
  pyvex,
  pyxbe,
  pyxdia,
  sortedcontainers,
  uefi-firmware,
}:

buildPythonPackage rec {
  pname = "cle";
  version = "10.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "cle";
    tag = "v${version}";
    hash = "sha256-lS/evB2tjMnPFKS4dNVkKT5yjZ2aU3iGcrIQDtPg0hM=";
  };

  # upstream pins arpy==1.1.1; nixpkgs ships a newer 2.x which works
  pythonRelaxDeps = [ "arpy" ];

  build-system = [ setuptools ];

  dependencies = [
    archinfo
    arpy
    cart
    minidump
    pefile
    pyelftools
    pyvex
    pyxbe
    pyxdia
    sortedcontainers
    uefi-firmware
    # cffi is used at runtime to compile SimProcedures
    cffi
  ];

  doCheck = false;

  pythonImportsCheck = [ "cle" ];

  meta = {
    description = "Binary loader for angr (CLE Loads Everything)";
    homepage = "https://github.com/angr/cle";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
  };
}
