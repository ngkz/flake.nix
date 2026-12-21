# Python SDK for microsandbox: PyO3 extension module over the runtime, plus the
# async Python client. Built from the workspace in the same release as the CLI.
{
  lib,
  fetchFromGitHub,
  rustPlatform,
  buildPythonPackage,
  python,
  pkg-config,
  cmake,
  aws-lc,
  sqlite,
  zstd,
  cacert,
  pytestCheckHook,
  pytest-asyncio,
  microsandbox,
  libkrunfw,
}:
let
  versions = import ./versions.nix;
  libkrunfwFile = "libkrunfw.so.${versions.libkrunfw.version}";
in
buildPythonPackage (finalAttrs: {
  pname = "microsandbox";
  version = versions.version;
  pyproject = true;

  src = fetchFromGitHub {
    owner = "superradcompany";
    repo = "microsandbox";
    tag = "v${finalAttrs.version}";
    hash = versions.srcHash;
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src;
    hash = versions.cargoHash;
  };

  # The SDK crate is a workspace member; the lock file and the vendored deps sit at the root
  cargoRoot = "../..";

  postPatch = ''
    cd sdk/python

    # RPATHs pointing into the workspace build directory
    rm ../../.cargo/config.toml

    # The wheel ships the host runtime pair, which the SDK resolves as
    # `_bundled/bin/msb` with the firmware in the sibling `lib/`. Nix builds both,
    # so nothing is downloaded at build or install time.
    install -Dm755 ${microsandbox}/libexec/msb microsandbox/_bundled/bin/msb
    install -Dm644 ${libkrunfw}/lib/${libkrunfwFile} microsandbox/_bundled/lib/${libkrunfwFile}
  '';

  env.PYO3_PYTHON = "${python}/bin/python3";

  # cmake is only a build tool of the libkrun -sys crate's build script
  dontUseCmakeConfigure = true;

  # `full` (the PyPI default) pulls in download-binaries, whose build script fetches the
  # release runtime pair; both providers are built in and the pair is staged above.
  maturinBuildFlags = [
    "--no-default-features"
    "--features"
    "local,remote"
  ];

  # Dep-gated workspace features make cargo-auditable's dep-graph walk fail
  auditable = false;

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    pkg-config
    cmake
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    sqlite
    zstd
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
    # The remote context verifies TLS with the platform trust store
    cacert
  ];

  env.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-certificates.crt";

  # Tests of the real local backend: they create a storage home under $TMPDIR, and the
  # private-storage ancestor check rejects `/`, which the Nix sandbox owns as `nobody`.
  deselectedTests = [
    "tests/test_checkpoint_removal.py::test_native_checkpoint_removal"
    "tests/test_checkpoint_removal.py::test_native_group_inspection"
    "tests/test_checkpoint_removal.py::test_native_group_removal[0]"
    "tests/test_checkpoint_removal.py::test_native_group_removal[1]"
    "tests/test_checkpoint_removal.py::test_native_group_removal[2]"
    "tests/test_snapshot_group_open.py::test_group_open"
    "tests/test_snapshot_import_admission.py::test_deferred_import_admission"
    "tests/test_storage.py::test_reports_and_pruning_use_the_captured_backend"
  ];

  installCheckPhase = ''
    runHook preInstallCheck

    # Outside the crate directory: the tests spawn interpreters that inherit this cwd,
    # and there the source package (no extension module) shadows the installed one.
    cd "$(mktemp -d)"
    pytest -p no:cacheprovider --import-mode=importlib \
      ${
        lib.concatMapStringsSep " " (t: "--deselect=${lib.escapeShellArg t}") finalAttrs.deselectedTests
      } \
      ${finalAttrs.src}/sdk/python/tests

    runHook postInstallCheck
  '';

  pythonImportsCheck = [ "microsandbox" ];

  meta = {
    description = "Python SDK for microsandbox, local-first microVM sandboxes";
    homepage = "https://github.com/superradcompany/microsandbox";
    changelog = "https://github.com/superradcompany/microsandbox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    # The staged runtime pair (CLI + firmware) is x86_64-linux only
    platforms = [ "x86_64-linux" ];
  };
})
