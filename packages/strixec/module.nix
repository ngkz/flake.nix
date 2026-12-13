# strixec: exposes the MS-S1 MAX embedded controller as /dev/strixec.
# Works without CONFIG_ACPI_EC_DEBUGFS and under Secure Boot kernel lockdown,
# unlike the debugfs interface used by ec_sys.
{
  lib,
  stdenv,
  fetchFromGitHub,
  linuxPackages,
  kernel ? linuxPackages.kernel,
  kernelModuleMakeFlags ? linuxPackages.kernelModuleMakeFlags,
}:
let
  inherit (import ./src.nix { inherit fetchFromGitHub; }) version src;
  kdir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation rec {
  pname = "strixec-module";
  name = "${pname}-${version}-${kernel.version}";
  inherit version src;

  sourceRoot = "${src.name}/module";

  hardeningDisable = [ "pic" ];

  nativeBuildInputs = kernel.moduleBuildDependencies;

  # Upstream Makefile defaults KDIR to the headers of the running kernel.
  # Install through kbuild's modules_install, which signs the module and
  # writes the .ko.cer the module aggregator merges.
  makeFlags = kernelModuleMakeFlags ++ [
    "KDIR=${kdir}"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=extra"
  ];

  installFlags = [
    "-C"
    kdir
    "M=$(PWD)"
  ];
  installTargets = [ "modules_install" ];

  meta = {
    description = "Kernel module exposing the Minisforum MS-S1 MAX embedded controller as /dev/strixec";
    homepage = "https://github.com/raimondomartire/ms-s1-max-fans-control";
    license = lib.licenses.gpl2Plus;
    platforms = [ "x86_64-linux" ];
  };
}
