# pyvex - Python interface to libVEX and VEX IR
# Upstream switched to scikit-build-core (cmake) and vendors libVEX as a git
# submodule, so we fetch with submodules and let scikit-build-core drive the
# cmake build.
{
  lib,
  stdenv,
  buildPythonPackage,
  buildPackages,
  fetchFromGitHub,
  cmake,
  ninja,
  scikit-build-core,
  bitstring,
  cffi,
}:

buildPythonPackage rec {
  pname = "pyvex";
  version = "10.0.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "pyvex";
    tag = "v${version}";
    fetchSubmodules = true;
    hash = "sha256-Ths+osivSyEYjd0oO364Rw8aLhTJjLJ9TPWuavUnE90=";
  };

  build-system = [ scikit-build-core ];

  # nixpkgs ships scikit-build-core 0.11.x; upstream pins ~=1.0.2 but 0.11
  # builds pyvex fine. Relax the pin so the no-isolation build env is happy.
  # Upstream also moved the version metadata to [[tool.dynamic-metadata]], which
  # only scikit-build-core >= 1.2 reads: 0.11 leaves the wheel version at 0.0.0,
  # so keep the 0.11-era [tool.scikit-build.metadata.version] table.
  # XXX drop this patch when nixpkgs ships scikit-build-core >= 1.2
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'scikit-build-core ~= 1.0.2' 'scikit-build-core' \
      --replace-fail '[[tool.dynamic-metadata]]' '[tool.scikit-build.metadata.version]' \
      --replace-fail 'field = "version"' ""
  '';

  nativeBuildInputs = [
    cmake
    ninja
  ];

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  dependencies = [
    bitstring
    cffi
  ];

  # scikit-build-core drives cmake itself
  dontUseCmakeConfigure = true;

  doCheck = false;

  pythonImportsCheck = [ "pyvex" ];

  meta = {
    description = "Python interface to libVEX and VEX IR";
    homepage = "https://github.com/angr/pyvex";
    license = with lib.licenses; [
      bsd2
      gpl3Plus
    ];
    platforms = lib.platforms.unix;
  };
}
