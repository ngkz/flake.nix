{
  lib,
  stdenv,
  fetchFromGitHub,
  linuxPackages,
  kernel ? linuxPackages.kernel,
  kernelModuleMakeFlags ? linuxPackages.kernelModuleMakeFlags,
}:
let
  upstreamVersion = "0.1.7";
  version = "${upstreamVersion}-unstable-2026-08-15";

  kdir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";

  ## Upstream has not been merging PRs.
  ## Nixpkgs maintainers are providing a
  ## repo with PRs merged until upstream is
  ## updated.
  src = fetchFromGitHub {
    owner = "amkillam";
    repo = "ryzen_smu";
    rev = "d2983668300dd2a598e5a7dc40e71ce0678cc270";
    hash = "sha256-OmEoycRO3hGkqueLa0i6AzmwMEbdkkPrwJkMyYxOTek=";
  };

  monitor-cpu = stdenv.mkDerivation {
    pname = "monitor-cpu";
    inherit version src;

    makeFlags = [
      "-C userspace"
      "CC=${stdenv.cc.targetPrefix}cc"
    ];

    installPhase = ''
      runHook preInstall

      install userspace/monitor_cpu -Dm755 -t $out/bin

      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "ryzen-smu-${kernel.version}";
  inherit version src;

  hardeningDisable = [ "pic" ];

  nativeBuildInputs = kernel.moduleBuildDependencies;

  # Install through kbuild's modules_install, which signs the module and
  # writes the .ko.cer the module aggregator merges. Pass the same kernel
  # here as to the build: kernelModuleMakeFlags pins the kernel build dir.
  makeFlags = kernelModuleMakeFlags ++ [
    "KERNEL_BUILD=${kdir}"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "INSTALL_MOD_DIR=kernel/drivers/ryzen_smu"
  ];
  buildFlags = [ "modules" ];
  installFlags = [
    "-C"
    kdir
    "M=$(PWD)"
  ];
  installTargets = [ "modules_install" ];

  postInstall = ''
    install ${monitor-cpu}/bin/monitor_cpu -Dm755 -t $out/bin
  '';

  meta = {
    description = "Linux kernel driver that exposes access to the SMU (System Management Unit) for certain AMD Ryzen Processors";
    homepage = "https://github.com/amkillam/ryzen_smu";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      Cryolitia
      phdyellow
      aleksana
      bradleyjones
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "monitor_cpu";
  };
}
