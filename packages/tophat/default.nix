# TopHat GNOME Shell extension
#
# Built from git source because the last upstream release (v24) predates
# GNOME 51. gnome51.patch (from upstream PRs #212, #216, #219) adds the
# GNOME 51 compatibility fixes: St.BoxLayout:vertical removal and the
# PopupMenu open/close options-object change.
{
  lib,
  stdenv,
  fetchFromGitHub,
  bash,
  nodejs,
  glib,
  gettext,
  gnome-shell,
  zip,
  unzip,
  yarn-berry_4-fetcher,
}:
let
  berry = yarn-berry_4-fetcher;
  uuid = "tophat@fflewddur.github.io";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "gnome-shell-extension-tophat";
  version = "25";

  src = fetchFromGitHub {
    owner = "fflewddur";
    repo = "tophat";
    rev = "c2ce8cffde0839a6678aad0a794208eede477707";
    hash = "sha256-+rm6rjEQuaUTrcrq2JYA429sUV677/mswXFJ/qdqA8s=";
  };

  # lockfileVersion 10: nixpkgs yarn-berry refuses the v8 lockfile
  patches = [
    ./gnome51.patch
    ./yarn-lock-v10.patch
  ];

  # upstream package.sh predates the compat.js added by the GNOME 51 patch
  # gettext 1.0 rejects the non-portable "utf8" charset name in de.po
  postPatch = ''
    substituteInPlace po/de.po --replace-fail "charset=utf8" "charset=UTF-8"
    substituteInPlace resources/package.sh \
      --replace-fail "#! /bin/bash" "#!${lib.getExe bash}" \
      --replace-fail "--extra-source=capacity.js" "--extra-source=capacity.js --extra-source=compat.js"
  '';

  offlineCache = berry.fetchYarnBerryDeps {
    # vendored copy of the patched yarn.lock; the hook compares it against the build tree
    yarnLock = ./yarn.lock;
    hash = "sha256-+5iUAAjwPlQmXIjnuouOtSBhtImNTBXj1yXrhtBjEsE=";
  };

  nativeBuildInputs = [
    bash # resources/package.sh shebang
    berry.yarnBerryConfigHook
    berry.yarn-berry
    nodejs
    glib
    gettext
    gnome-shell # gnome-extensions pack
    zip
    unzip
  ];

  buildPhase = ''
    runHook preBuild

    yarn build
    HOME=$PWD ./resources/package.sh

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    ext="$out/share/gnome-shell/extensions/${uuid}"
    mkdir -p "$ext"
    unzip -d "$ext" "${uuid}.v${finalAttrs.version}.shell-extension.zip"

    runHook postInstall
  '';

  passthru = {
    extensionUuid = uuid;
    extensionPortalSlug = "tophat";
  };

  meta = {
    description = "View CPU, memory, disk, and network activity in the GNOME top bar";
    homepage = "https://github.com/fflewddur/tophat";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
