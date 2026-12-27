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
  nanobind,
  python,
  scikit-build-core,
  bitstring,
  cffi,
}:

buildPythonPackage rec {
  pname = "pyvex";
  version = "10.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "pyvex";
    tag = "v${version}";
    fetchSubmodules = true;
    hash = "sha256-eLtOB729MWpQtpMQptuV2FKWmotmrxG7X+9qvkeMOow=";
  };

  build-system = [
    nanobind
    scikit-build-core
  ];

  # nixpkgs ships scikit-build-core 0.11.x; upstream pins ~=1.0.2 but 0.11
  # builds pyvex fine. Relax the pin so the no-isolation build env is happy.
  # Upstream also moved the version metadata to [[tool.dynamic-metadata]], which
  # only scikit-build-core >= 1.2 reads: 0.11 leaves the wheel version at 0.0.0,
  # so keep the 0.11-era [tool.scikit-build.metadata.version] table.
  # XXX drop this patch when nixpkgs ships scikit-build-core >= 1.2
  # Upstream switched the C bindings to nanobind (10.0.9) and wants >= 3.0;
  # nixpkgs ships 2.13.x, whose API covers everything pyvex uses.
  # XXX switch to the nanobind 3.x pin once nixpkgs ships it
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'scikit-build-core ~= 1.0.2' 'scikit-build-core' \
      --replace-fail 'nanobind >= 3.0' 'nanobind' \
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

  # nanobind (a build-system dep) keeps its cmake config in site-packages, off
  # cmake's default search path.
  preConfigure = ''
    export nanobind_DIR="${nanobind}/${python.sitePackages}/nanobind/cmake"
  '';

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
