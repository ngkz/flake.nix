# Local-first microVM runtime (libkrun-based): CLI `msb` with the guest agent embedded
{
  lib,
  fetchFromGitHub,
  rustPlatform,
  makeWrapper,
  pkg-config,
  cmake,
  aws-lc,
  sqlite,
  zstd,
  glibc,
  libkrunfw,
}:
let
  versions = import ./versions.nix;
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "microsandbox";
  version = versions.version;

  src = fetchFromGitHub {
    owner = "superradcompany";
    repo = "microsandbox";
    tag = "v${finalAttrs.version}";
    hash = versions.srcHash;
  };

  # Computed on the pre-patch source tree, as removing .cargo/config.toml does not
  # change the vendored dependency graph.
  cargoHash = versions.cargoHash;

  # Dep-gated workspace features make cargo-auditable's dep-graph walk fail
  auditable = false;

  nativeBuildInputs = [
    pkg-config
    cmake
    makeWrapper
    rustPlatform.bindgenHook
  ];
  # cargoSetupHook points -sys crates at the system libraries
  buildInputs = [
    aws-lc
    sqlite
    zstd
  ];

  postPatch = ''
    # RPATHs pointing into the workspace build directory
    rm .cargo/config.toml
  '';

  # Two phases: 1) agentd statically, it runs inside the microVM, hence crt-static;
  # 2) the CLI with the agent embedded and download-binaries off, otherwise the build
  # fetches release binaries from GitHub.
  buildPhase = ''
    runHook preBuild

    RUSTFLAGS="-C target-feature=+crt-static -L native=${glibc.static}/lib" \
      cargo build --frozen --profile ci -p microsandbox-agentd \
        --target x86_64-unknown-linux-gnu

    mkdir -p "$TMPDIR/embed"
    cp target/x86_64-unknown-linux-gnu/ci/agentd "$TMPDIR/embed/agentd"
    export MSB_EMBED_ARTIFACTS_DIR="$TMPDIR/embed"

    cargo build --frozen --profile ci --no-default-features \
      --features embed-binaries,net,ssh -p microsandbox-cli

    runHook postBuild
  '';

  # Only `msb` next to it: the CLI resolves its runtime "beside itself" and can
  # self-update, so extra binaries in bin/ would be picked up. The unwrapped CLI
  # goes to libexec/ for consumers that embed it (the Python SDK's runtime bundle).
  installPhase = ''
    runHook preInstall

    install -Dm755 target/ci/msb $out/libexec/msb

    # The pair is strict: the firmware is only accepted together with MSB_PATH
    # (see sdk/rust/lib/config/mod.rs)
    makeWrapper $out/libexec/msb $out/bin/msb \
      --set-default MSB_PATH $out/libexec/msb \
      --set-default MSB_LIBKRUNFW_PATH ${libkrunfw}/lib/libkrunfw.so.${versions.libkrunfw.version}

    runHook postInstall
  '';

  # Workspace tests spawn real microVMs (vm_tests in the runtime crate)
  doCheck = false;

  meta = {
    description = "Local-first microVM runtime for untrusted workloads (libkrun-based)";
    homepage = "https://github.com/superradcompany/microsandbox";
    license = lib.licenses.asl20;
    mainProgram = "msb";
    # The agentd target is hard-coded in buildPhase
    platforms = [ "x86_64-linux" ];
  };
})
