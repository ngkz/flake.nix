{
  lib,
  buildNpmPackage,
  fetchzip,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  ripgrep,
  makeBinaryWrapper,
}:
buildNpmPackage (finalAttrs: {
  pname = "pi-coding-agent";
  version = "1.11.0";

  src = fetchzip {
    url = "https://github.com/earendil-works/pi/releases/download/v${finalAttrs.version}/pi-${finalAttrs.version}-source.tar.gz";
    hash = "sha256-XHocd7qaRuFhFsoKo8F4+sHggYPP/tjUgAoBj6KYrKM=";
  };

  npmDepsHash = "sha256-ehyKZrAkc15DEhNZhLSx3PkvmBmXBFTxPlAeWEX9iX8=";

  npmWorkspace = "packages/coding-agent";

  # Skip native module rebuild for unneeded workspaces (e.g. canvas from web-ui)
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  # Build workspace dependencies in order using npm workspaces,
  # then the coding-agent. Matching npm run build:offline.
  buildPhase = ''
    runHook preBuild

    # Build workspace deps in order (matching npm run build:offline).
    # chord, durable and env are not coding-agent dependencies; protocol, client
    # and server were removed in 1.2.0. pi-schema is the JSON Schema validator
    # pi-ai and pi-agent-core switched to in 1.5.0 (replacing TypeBox).
    npm run build --workspace=packages/tui
    npm run build --workspace=packages/telemetry
    npm run build --workspace=packages/schema
    npm run build --workspace=packages/codemode
    npm run build --workspace=packages/mcp
    npm run build:offline --workspace=packages/ai
    npm run build --workspace=packages/agent
    npm run build --workspace=packages/coding-agent

    runHook postBuild
  '';

  # npm workspace symlinks in the output point into packages/ which
  # doesn't exist there. Replace runtime deps with built content and
  # delete the rest.
  postInstall = ''
    local nm="$out/lib/node_modules/pi-monorepo/node_modules"

    # Replace workspace deps needed at runtime with real copies
    for ws in @earendil-works/pi-telemetry:packages/telemetry \
              @earendil-works/pi-schema:packages/schema \
              @earendil-works/pi-ai:packages/ai \
              @earendil-works/pi-codemode:packages/codemode \
              @earendil-works/pi-mcp:packages/mcp \
              @earendil-works/pi-agent-core:packages/agent \
              @earendil-works/pi-tui:packages/tui; do
      IFS=: read -r pkg src <<< "$ws"
      rm "$nm/$pkg"
      cp -r "$src" "$nm/$pkg"
    done

    # Delete remaining workspace symlinks (packages/* and apps/* workspaces
    # like p2/p3 that aren't installed into the output)
    find "$nm" -type l -lname '*/packages/*' -delete

    # Clean up dangling symlinks (workspace links, .bin entries)
    find "$nm" -xtype l -delete
  '';
  postFixup = "wrapProgram $out/bin/pi --prefix PATH : ${lib.makeBinPath [ ripgrep ]}";

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgram = "${placeholder "out"}/bin/pi";
  versionCheckProgramArg = "--version";

  meta = {
    description = "Coding agent CLI with read, bash, edit, write tools and session management";
    homepage = "https://pi.dev";
    downloadPage = "https://www.npmjs.com/package/@earendil-works/pi-coding-agent";
    changelog = "https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ munksgaard ];
    mainProgram = "pi";
  };
})
