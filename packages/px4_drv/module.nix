{
  lib,
  stdenv,
  fetchFromGitHub,
  linuxPackages,
  kernel ? linuxPackages.kernel,
  kernelModuleMakeFlags ? linuxPackages.kernelModuleMakeFlags,
}:

let
  srcinfo = import ./src.nix { inherit fetchFromGitHub; };
  kdir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation rec {
  pname = "px4_drv-module-${version}-${kernel.version}";
  inherit (srcinfo) version src;

  nativeBuildInputs = kernel.moduleBuildDependencies;

  sourceRoot = "${src.name}/driver";

  # Install through kbuild's modules_install, which signs the module and
  # writes the .ko.cer the module aggregator merges.
  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    kdir
    "M=$(PWD)"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=misc"
  ];

  # The Makefile default target builds the bare .ko without writing
  # modules.order, which modules_install installs from.
  buildPhase = ''
    runHook preBuild

    echo <<'EOS' >revision.h
      // revision.h

      #ifndef __REVISION_H__
      #define __REVISION_H__

      #define REVISION_NUMBER "1"
      #define REVISION_NAME   "tags/v${version}"
      #define COMMIT_HASH "${version}"

      #endif
    EOS
    make $makeFlags modules

    runHook postBuild
  '';

  installTargets = [ "modules_install" ];

  meta = with lib; {
    description = "Unofficial Linux / Windows (WinUSB) driver for PLEX PX4/PX5/PX-MLT series ISDB-T/S receivers";
    license = licenses.gpl2;
    platforms = platforms.linux;
  };
}
