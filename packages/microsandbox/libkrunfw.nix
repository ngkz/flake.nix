# libkrunfw for microsandbox: the guest kernel bundle the CLI dlopens.
# Not interchangeable with nixpkgs' libkrunfw: this fork exports a 3-argument
# krunfw_get_kernel (guest address, entry point, size), upstream exports 2.
{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  bc,
  bison,
  flex,
  elfutils,
  zlib,
  openssl,
  perl,
  patch,
  cpio,
  xz,
  python3,
}:
let
  inherit (import ./versions.nix) libkrunfw;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "libkrunfw";
  version = libkrunfw.version;

  src = fetchFromGitHub {
    owner = "superradcompany";
    repo = "libkrunfw";
    rev = libkrunfw.rev;
    hash = libkrunfw.hash;
  };

  # The kernel the bundle carries, from the URL pinned in the fork Makefile
  kernelSrc = fetchurl {
    url = "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${libkrunfw.kernelVersion}.tar.gz";
    hash = libkrunfw.kernelHash;
  };

  nativeBuildInputs = [
    bc
    bison
    flex
    elfutils
    zlib
    openssl
    perl
    patch
    cpio
    xz
    # bin2cbundle.py reads the vmlinux ELF sections
    (python3.withPackages (ps: [
      ps.pyelftools
    ]))
  ];

  # The Makefile runs ./scripts/apply-kernel-patches.sh, whose `env` shebang has
  # no target in the sandbox
  patchPhase = ''
    runHook prePatch

    patchShebangs scripts

    runHook postPatch
  '';

  # Staged where the Makefile expects it, so its curl rule never runs
  postUnpack = ''
    mkdir -p "$sourceRoot/tarballs"
    cp ${finalAttrs.kernelSrc} "$sourceRoot/tarballs/linux-${libkrunfw.kernelVersion}.tar.gz"
    chmod +w "$sourceRoot/tarballs/linux-${libkrunfw.kernelVersion}.tar.gz"
  '';

  # Unpacks the kernel, applies patches/, merges config-libkrunfw_x86_64, builds vmlinux,
  # converts it to kernel.c and links the shared library. Its KBUILD_BUILD_* flags pin
  # the version string, so the build is reproducible.
  buildPhase = ''
    runHook preBuild

    make -j$NIX_BUILD_CORES

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 libkrunfw.so.${finalAttrs.version} $out/lib/libkrunfw.so.${finalAttrs.version}
    ln -s libkrunfw.so.${finalAttrs.version} $out/lib/libkrunfw.so.${libkrunfw.abi}
    ln -s libkrunfw.so.${libkrunfw.abi} $out/lib/libkrunfw.so

    runHook postInstall
  '';

  meta = {
    description = "Guest kernel bundle that microsandbox microVMs boot";
    homepage = "https://github.com/superradcompany/libkrunfw";
    changelog = "https://github.com/superradcompany/libkrunfw/tree/${libkrunfw.rev}";
    # The bundle carries a Linux kernel image
    license = lib.licenses.gpl2Only;
    platforms = [ "x86_64-linux" ];
  };
})
