# Vendored Python 2.7 stack for umap2.
#
# nixpkgs 26.11 removed python27 and its python27.pkgs scope. The interpreter
# is the nixos-26.05 cpython/2.7 expression (2.7.18.12, ActiveState's
# extended-support fork; matches the permittedInsecurePackages entries in
# nixpkgs.nix) built against the current package set. mkPy2Package replaces
# the removed buildPythonPackage scope with a plain setup.py-install helper.
{ pkgs }:
let
  inherit (pkgs) lib;

  python27 = pkgs.callPackage ./cpython-2.7 {
    # self is only referenced by the stubbed-out passthruFun (.pkgs scope).
    self = null;
    sourceVersion = {
      major = "2";
      minor = "7";
      patch = "18";
      suffix = ".12"; # ActiveState's Python 2 extended support
    };
    hash = "sha256-RuEgfpags9wJm9Xe0daotqUx4knABEUc7DvtgnQXEfE=";
    # The .pkgs scope is gone; keep only the attrs the interpreter expression
    # pulls in through its `with passthru;`.
    passthruFun =
      {
        sitePackages,
        libPrefix,
        executable,
        pythonVersion,
        pythonOnBuildForHost,
        ...
      }@args:
      args;
  };

  site = d: "${d}/lib/python2.7/site-packages";

  # Minimal replacement for the python27.pkgs buildPythonPackage: installs a
  # setup.py package into the site-packages dir and exposes the transitive
  # PYTHONPATH (passthru.pyPath) so import checks and bin wrappers resolve
  # dependencies without a python setup hook.
  mkPy2Package =
    {
      pname,
      version,
      src,
      propagatedBuildInputs ? [ ],
      nativeBuildInputs ? [ ],
      pythonImportsCheck ? [ ],
      # setuptools for running setup.py; false bootstraps setuptools itself
      # (whose source bundles setuptools, so plain distutils suffices).
      withSetuptools ? true,
      ...
    }@attrs:
    let
      fullPyPath = lib.concatStringsSep ":" (
        [ (site (placeholder "out")) ] ++ map (d: d.pyPath) propagatedBuildInputs
      );
    in
    pkgs.stdenv.mkDerivation (
      builtins.removeAttrs attrs [
        "pyproject"
        "build-system"
        "pythonImportsCheck"
        "doCheck"
        "withSetuptools"
      ]
      // {
        inherit
          pname
          version
          src
          propagatedBuildInputs
          ;
        nativeBuildInputs = [
          python27
          pkgs.unzip
        ]
        ++ lib.optionals withSetuptools [ setuptools ]
        ++ [ pkgs.makeWrapper ]
        ++ nativeBuildInputs;
        dontConfigure = true;
        dontBuild = true;
        PYTHONPATH = fullPyPath;
        installPhase = ''
          runHook preInstall
          mkdir -p $out/lib/python2.7/site-packages
          # setuptools packages install without the egg/bdist_egg path; plain
          # distutils setup.py scripts reject the setuptools flag.
          python setup.py install --prefix=$out \
            --single-version-externally-managed --record installed.txt \
            || python setup.py install --prefix=$out
          runHook postInstall
        '';
        postInstall = ''
          for f in $out/bin/*; do
            [ -e "$f" ] || continue
            mkdir -p $out/libexec
            mv "$f" $out/libexec/
            makeWrapper $out/libexec/$(basename $f) $f --prefix PYTHONPATH : "$PYTHONPATH"
          done
        '';
        doInstallCheck = pythonImportsCheck != [ ];
        installCheckPhase = ''
          export PYTHONPATH=${fullPyPath}
          ${lib.concatMapStringsSep "\n" (m: ''python -c "import ${m}"'') pythonImportsCheck}
        '';
        passthru.pyPath = fullPyPath;
      }
    );

  setuptools = mkPy2Package {
    pname = "setuptools";
    version = "44.0.0"; # last python2 release
    src = pkgs.fetchPypi {
      pname = "setuptools";
      version = "44.0.0";
      extension = "zip";
      hash = "sha256-5br3cj5buDgvwUbjMDKyQe/GMxQhGjoSCqpV1i0rsAg=";
    };
    pythonImportsCheck = [ "setuptools" ];
    withSetuptools = false;
    nativeBuildInputs = [ pkgs.unzip ];
  };

  py2Scope = scope: pkgs.callPackage scope { buildPythonPackage = mkPy2Package; };

  six = py2Scope ./six.nix;
  urllib3 = py2Scope ./urllib3.nix;
  chardet = py2Scope ./chardet.nix;
  idna = py2Scope ./idna.nix;
  certifi = py2Scope ./certifi.nix;
  requests = pkgs.callPackage ./requests.nix {
    buildPythonPackage = mkPy2Package;
    inherit
      urllib3
      idna
      chardet
      certifi
      ;
  };
  bitarray = py2Scope ./bitarray.nix;
  bitstring = pkgs.callPackage ./bitstring.nix {
    buildPythonPackage = mkPy2Package;
    inherit bitarray;
  };
  docopt = py2Scope ./docopt.nix;
  pyserial = py2Scope ./pyserial.nix;
in
{
  inherit python27 setuptools mkPy2Package;
  inherit
    six
    requests
    urllib3
    chardet
    idna
    certifi
    bitarray
    bitstring
    docopt
    pyserial
    ;
}
