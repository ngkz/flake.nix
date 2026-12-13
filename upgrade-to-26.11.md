# Upgrade to NixOS 26.11 "Zokor"

Progress log for the flake-nix 26.05 → 26.11 upgrade. Latest stable: **26.11**
(NixOS 26.11 "Zokor", nixpkgs 26.11, home-manager release-26.11).

## Status log

- [x] Research: latest stable = 26.11; local `~/misc/nixpkgs` on `nixos-26.11`,
      `~/misc/home-manager` on `release-26.11`.
- [x] Read NixOS 26.11 + nixpkgs 26.11 + home-manager 26.11 release notes,
      filtered for this config.
- [x] stateVersion scan (NixOS + HM): no stateVersion in this repo; host
      configs (26.05) live in `~/projects/allpc/dotfiles`.
- [x] Version probes on 26.11: rustc 1.99.1, z3 5.4.1, kernel 6.18.67,
      python3 3.14.10, gcc 16, ghidra 12.2, gdb 17.2, scikit-build-core 1.0.2,
      angr (nixpkgs) 10.0.7, llama-cpp 1.0.0, klee 3.3, username-anarchy 0.5,
      pi-coding-agent 1.6.0, cxxheaderparser 1.9.2, xdis 6.3.0, pypcode 4.1.0,
      pydemumble 0.1.3, uncompyle6 3.9.3.
- [x] Draft plan (below). Awaiting approval.
- [x] Review round 1 — decisions: drop llama-cpp before upgrade; vendor
      Python 2.7 for umap2; drop same-version duplicates (pypcode, pydemumble,
      uncompyle6, xdis, klee); dotfiles NOT upgraded in this session.
- [x] Empirical test: built nixpkgs 26.11 `python3Packages.angr` (10.0.7) —
      compiles (rustc 1.99 + GCC16, native ext links z3 5.4.1) but **fails
      pythonImportsCheckPhase**: `TypeError: 'CLexer' object is not callable`
      — angr's `sim_type.py` pycparser monkeypatch (scope_stack hack) breaks
      on pycparser 3.12 (26.11 ships 3.12, no 3.11 alias). angr 10.0.8's
      `sim_type.py` is byte-identical to 10.0.7 → custom angr breaks too.
- [x] Review round 2: gef-bata stays on flake-local angr; custom angr gets a
      pinned pycparser 3.11 (26.05 recipe, tag release_v3.11.0,
      sha256-6eKc+p3xLyRPo3oCWP/dbMpHlkBXLy8XiGR0gTEHI2E=).
- [x] Identified upstream tracking issue: NixOS/nixpkgs#596060, fixed by PR
      #596528 (master/27.05, merged 2026-12-03, `66be7af`): angr gets
      `pycparser-3.12-compat.patch` = angr/angr@9411b1b87d (PR #7883),
      sha256-6rzyAs4hlSNY8pSb2Sv9OJbXozxF1+W82cFH1Lr7CLQ=; pycparser dropped
      from relaxDeps. NOT backported to release-26.11 (angr recipe last
      touched 2026-11-16) → stays broken on 26.11.
- [x] Verified fix commit 9411b1b87d is NOT in v10.0.8 (diverged) → custom
      angr needs the same patch. Supersedes the pycparser-3-11 pin idea.
- [x] Review round 3: ptrlib — drop the `disabled = pythonOlder "3.10"` line
      outright (no Python < 3.10 in nixpkgs anymore), no
      meta.problems.unsupportedPython conversion.
- [x] Review round 4: umap2 — copy the Python 2.7 derivations into
      `packages/umap2/` (not a 25.05 channel import). Verified: nixos-26.05
      `cpython/2.7/` = default.nix + 20 patches (2.7.18.12, source hash
      sha256-RuEgfpags9wJm9Xe0daotqUx4knABEUc7DvtgnQXEfE=); all build deps
      (bzip2, expat, libffi, gdbm, db=db5, ncurses, openssl, readline, sqlite,
      zlib) exist in 26.11. `python27.pkgs` scope machinery is gone →
      self-contained mini py2 scope from the 10 already-vendored dep recipes.
- [x] Step 1 (2026-12-13): dropped llama-cpp — `git rm packages/llama-cpp/`
      (incl. update.sh), removed entry from `packages/default.nix`, removed
      README table row.
- [x] Step 2: `flake.nix` nixpkgs input → nixos-26.11; `nix flake update`
      → nixpkgs 26.11.2320 (ff8c1669a92f, 2026-12-12); README snippets
      `26.05` → `26.11`.
- [x] Step 3: umap2 vendors Python 2.7 — copied nixos-26.05
      `cpython/2.7/` (21 files, + `no-win64-workaround.patch`,
      `sitecustomize.py` from siblings, refs patched) →
      `packages/umap2/python/cpython-2.7/`; new `python/default.nix` loader:
      interpreter via `callPackage` with stubbed `passthruFun` (returns its
      args, which the expression needs via `with passthru;`), `mkPy2Package`
      (setup.py-install helper replacing `python27.pkgs`; site dir mkdir,
      `--single-version-externally-managed` with distutils fallback,
      unzip, bin wrapping, transitive `passthru.pyPath`), py2 setuptools
      44.0.0 bootstrap, all 10 vendored dep recipes (hashes converted
      hex/base32 → SRI). `packages/umap2/default.nix` rewired; umap2.nix
      arg `buildPythonApplication`.
      Verified: python-2.7.18.12 builds under GCC16; `umap2emulate --help`
      runs.
- [x] Step 4: angr — removed `z3-5`/`z3-solver-5` + `packages/z3-5/`; pass
      `python3Packages.z3-solver` (z3 5.4.1); stable cargo/rustc/rustPlatform
      (rustc 1.99.1); added upstream pycparser-3.12-compat fetchpatch +
      dropped pycparser from relaxDeps; README row removed.
      Verified: `.\#angr` builds, pythonImportsCheck passes on py3.14
      (exercises the patch).
- [x] Step 5: gef-bata — kept flake-local angr, XXX now references #596060
      (nixpkgs angr 10.0.7 import-crashes on pycparser 3.12, no 26.11
      backport).
- [x] Step 6: removed `nixpkgs-unstable` input (flake.nix, lock), `unstable`
      overlay (overlays.nix, nixpkgs.nix).
- [x] Step 7: dropped pypcode, pydemumble, uncompyle6, xdis, klee (git rm +
      default.nix + klee flake check + README rows); angr/cle now use
      nixpkgs pypcode/pydemumble via callPackage injection.
- [x] Step 8: ptrlib — removed `disabled = pythonOlder "3.10"` + arg.
- [x] Step 9: cvc5 pin OK (nixpkgs cvc5 still 1.4.2); qiling comment to be
      updated after build verification.
- [ ] Execute (in progress)

# Upgrade plan

## Relevant release notes

### High impact

- **Python 2 removed from the top-level package set** (nixpkgs 26.11):
  `python2`, `python27`, `python2Packages`, ... now `throw`.
  → `packages/umap2` takes top-level `python27` via `callPackage` and **fails to
  evaluate**. Needs vendoring a py2 interpreter into the package, a community
  python2 flake input, or dropping `umap2`.
- **`buildPythonPackage`/`buildPythonApplication` set `__structuredAttrs = true`
  by default** (nixpkgs 26.11) → custom Python packages (angr suite, autorecon,
  ptrlib, cle, pyvex, ...) must be re-built and fixed if phases break.
- **`rustPlatform.cargoSetupHook` forces common C libs to nixpkgs copies**
  (aws-lc, openssl, libz, libsqlite3, zstd, libgit2, sodium, rustonig, libssh2,
  duckdb, jemalloc) → affects angr's Rust native extension (links libz3);
  verify with the flake's angr crackme check.
- **python3 default 3.13 → 3.14** — all `python3Packages.*` custom packages
  rebuild under 3.14.
- **GCC 15 → 16** — native builds: klee, dynamorio, e9patch, qbdi, crosvm,
  r8152, ceccomp, overlayfs-tools, llama-cpp.
- Linux kernel default 6.18.67; gdb 17.2; ghidra 12.2 (gef-bata, ghidra modules
  rebuild against these).

### Low impact

- NixOS `services.llama-cpp` module options removed in favor of structured
  `services.llama-cpp.settings` — not used by this repo (dotfiles calidus uses
  custom systemd units + `pkgs.ngkz.llama-cpp`).
- `systemd.user.extraConfig` removed — not used in this repo.
- `programs.fuse` now opt-in — check dotfiles hosts for bare `fusermount3`
  consumers (borg/restic/rclone mounts) after upgrade.
- `networking.firewall.checkReversePath` default → `"loose"` (dotfiles;
  relevant to tailscale exit node — verify post-reboot).
- PostgreSQL default 18 for stateVersion ≥ 26.11, `services.freenet` →
  `hyphanet`, nextcloud35 default, Flarum 2, Grav 2 — none used.
- `meta.problems.unsupportedPython` replaces `disabled` for Python packages
  (canonical form now `<pkg> ? meta.problems.unsupportedPython`).

## State breaking changes

- This repo contains **no** `stateVersion`; hosts are in `~/projects/allpc/dotfiles`
  (`26.05` on calidus, fruitii, kali, mauritius, peregrine, redfooted, rednecked).
- NixOS 26.11 stateVersion-gated changes (from `git grep` on `nixos-26.11`):
  PostgreSQL 18 default, hyphanet user/dir rename, Flarum 2, Nextcloud 35,
  Grav 2, taskchampion-sync-server DynamicUser (26.05-gated). **None affect
  these hosts** (no postgres/nextcloud/flarum/grav/hyphanet services).
- Home Manager 26.11 stateVersion-gated changes: Vicinae browser integration
  defaults, `programs.nushell.loadSessionVariables` default `true`, notmuch
  defaults, Darwin firefox `configPath`. **None used in dotfiles.**
- → Bumping `system.stateVersion`/`home.stateVersion` 26.05 → 26.11 in
  dotfiles is safe; no data migration needed.

## Obsolete workarounds

- `packages/default.nix` L109-113: angr built with `pkgs.unstable.cargo/rustc/
  rustPlatform` "needs rustc >= 1.96, stable ships 1.95" → **stable 26.11 ships
  rustc 1.99.1; drop the override** (+ `packages/angr/default.nix` L14 XXX).
- `packages/z3-5` + `z3-solver-5` (z3 5.1 rebuilt from nixpkgs-unstable because
  "stable ships 4.16") → **stable 26.11 ships z3 5.4.1**; drop `z3-5`,
  `z3-solver-5` and pass `python3Packages.z3-solver` (z3 5.4.1, same pairing
  nixpkgs' own angr 10.0.7 uses) to `packages/angr`. Remove README table row.
- `packages/gef-bata/default.nix` L46: "switch back to ps.angr ... 26.05 misses
  setuptools-rust" (NixOS/nixpkgs#501379): the setuptools-rust breakage IS
  fixed on 26.11 (build compiles with rustc 1.99/GCC16, links z3 5.4.1),
  **but** angr 10.0.7 now fails `pythonImportsCheckPhase` on pycparser 3.12
  (`'CLexer' object is not callable`, verified locally). → **keep gef-bata on
  the flake-local angr**; update the XXX to track pycparser 3.12.
- NEW: custom angr (10.0.8; `sim_type.py` identical to 10.0.7) breaks on
  pycparser 3.12 too. Fix like nixpkgs master (#596528): add upstream
  `pycparser-3.12-compat.patch` (angr/angr@9411b1b87d, fetchpatch
  sha256-6rzyAs4hlSNY8pSb2Sv9OJbXozxF1+W82cFH1Lr7CLQ=) to `packages/angr`
  and drop `pycparser` from `pythonRelaxDeps`. No pycparser version pin
  needed.
- `packages/pyvex` "drop patch when nixpkgs ships scikit-build-core >= 1.2" →
  26.11 ships 1.0.2. **Keep.**
- `packages/qiling/default.nix` comment "pass on 26.05" → re-verify, update to
  26.11.
- `packages/cvc5-python` "XXX update needed when cvc5 upgrade" → check 26.11
  cvc5 version; bump the python bindings pin if cvc5 moved.
- `pkgs.unstable` usages (all 3): angr toolchain (→ stable), z3-5 (→ stable,
  via input removal), `llama-cpp` L48 (dropped, decision 1). With all three
  gone, remove the `nixpkgs-unstable` input from `flake.nix` and the `unstable`
  overlay from `overlays.nix` + its application in `nixpkgs.nix`.

## Other breaking changes

- **umap2 (python27)** — vendor the Python 2.7 derivations (decision 2):
  copy `pkgs/development/interpreters/python/cpython/2.7/` (default.nix + 20
  patches, 2.7.18.12 → matches `permittedInsecurePackages`) from nixos-26.05
  into `packages/umap2/python/cpython-2.7/` and callPackage it against 26.11
  pkgs (all deps verified present). `python27.pkgs` is gone in 26.11 → build
  a minimal local py2 scope: setup.py-install helper + the 10 already-vendored
  dep recipes (six, docopt, pyserial, bitstring, bitarray,
  requests/urllib3/chardet/idna/certifi) + py2 setuptools/pip, then rebuild
  kittyfuzzer + umap2 on top. Risk: py2.7.18 under GCC 16 — validated by
  `build-all`; fall back to an older gcc for the interpreter if needed.
- ptrlib: drop `disabled = pythonOlder "3.10"` + the `pythonOlder` arg
  outright — no interpreter < 3.10 in nixpkgs, the check is dead code.

## Remaining TODO/XXX/FIXMEs (kept, not obsolete)

- `packages/pyvex` scikit-build-core pin (nixpkgs has 1.0.2 < 1.2).
- `packages/cvc5-python` XXX (re-check pin against 26.11 cvc5 during build).
- `packages/adwaita-colors-icon-theme` L65 XXX — informational, keep.
- `home/tmpfs-as-home.nix` L46 TODO — real feature gap (remove stale symlinks
  from old generations), keep.

## Duplicate packages (step 9: nixpkgs 26.11 vs packages/) — DECIDED

| Custom            | Custom | 26.11  | Decision                                       |
|-------------------|--------|--------|------------------------------------------------|
| llama-cpp         | 1.1.1  | 1.0.0  | **DROP before upgrade** (decision 1)           |
| pypcode           | 4.1.0  | 4.1.0  | **DROP** → nixpkgs (verify angr checks)        |
| pydemumble        | 0.1.3  | 0.1.3  | **DROP** → nixpkgs                             |
| uncompyle6        | 3.9.3  | 3.9.3  | **DROP** → nixpkgs (nixpkgs xdis 6.3.0)        |
| xdis              | 6.3.1  | 6.3.0  | **DROP** with uncompyle6 (only its consumer)   |
| klee              | 3.3    | 3.3    | **DROP** → nixpkgs; remove its flake check     |
| z3-5              | 5.1    | 5.4.1  | **DROP** (workaround section)                  |
| angr/archinfo/cle/pyvex | 10.0.8 | 10.0.7 | keep custom (newer, suite-pinned)            |
| cxxheaderparser   | 2.2.0  | 1.9.2  | keep custom (angr needs 2.x)                   |
| username-anarchy  | 0.6    | 0.5    | keep custom (newer)                            |
| pi-coding-agent   | 1.9.1  | 1.6.0  | keep custom (newer)                            |

## Decisions (review round 1)

1. **llama-cpp: DROP** the custom package before the upgrade (remove
   `packages/llama-cpp/`, `llama-cpp` entry in `packages/default.nix`, README
   row). `pkgs.ngkz.llama-cpp` disappears; dotfiles calidus migration is the
   user's job (scope: dotfiles handled later, decision 4).
2. **umap2: vendor Python 2.7** (frozen nixos-25.05 channel tarball pinned by
   sha256, imported inside the package).
3. **Drop duplicates**: pypcode, pydemumble, uncompyle6, xdis, klee.
4. **Dotfiles: out of scope** — user handles its 26.11 upgrade separately.

## Plan

1. Keep this file as the running progress log (update every step).
2. **Drop llama-cpp before the upgrade** (decision 1): delete
   `packages/llama-cpp/` (incl. update.sh), remove the `llama-cpp` entry from
   `packages/default.nix`, remove README index row.
3. `flake.nix`: nixpkgs input `nixos-26.05` → `nixos-26.11`;
   `nix flake update` (nixpkgs, devshell, flake-utils).
4. README.md: `nixos-26.05` → `nixos-26.11` (usage snippets L38, L97).
5. **umap2: vendor the Python 2.7 derivations** (decision 2): copy
   `cpython/2.7/` (default.nix + 20 patches) from nixos-26.05 into
   `packages/umap2/python/cpython-2.7/`; callPackage it against 26.11 pkgs
   (sourceVersion 2.7.18.12, hash sha256-RuEgfpags9wJm9Xe0daotqUx4knABEUc7DvtgnQXEfE=);
   replace `python27.pkgs` with a minimal local py2 scope (setup.py-install
   helper + 10 vendored dep recipes + py2 setuptools/pip); rebuild kittyfuzzer
   + umap2 on top.
6. Remove obsolete workarounds:
   1. angr: stable cargo/rustc/rustPlatform; update XXX comments in
      `packages/angr/default.nix` + `packages/default.nix`.
   2. Delete `packages/z3-5/`, `z3-5`/`z3-solver-5` in `packages/default.nix`;
      pass `python3Packages.z3-solver` (z3 5.4.1) to angr; drop README row.
   3. gef-bata: keep flake-local angr (nixpkgs angr 10.0.7 fails import check
      on pycparser 3.12, verified locally); update the XXX comment.
   4. Add upstream `pycparser-3.12-compat.patch` (angr/angr@9411b1b87d, the
      nixpkgs#596528 fix, not backported to 26.11) to `packages/angr` and
      drop `pycparser` from `pythonRelaxDeps`.
   5. With llama-cpp/z3-5/toolchain gone: remove `nixpkgs-unstable` input from
      `flake.nix`, `unstable` overlay from `overlays.nix`, its application in
      `nixpkgs.nix`.
7. Drop duplicates (decision 3): delete `packages/{pypcode,pydemumble,uncompyle6,xdis,klee}`
   (+ update.sh); switch angr-suite args to `pkgs.python3Packages.{pypcode,pydemumble}`;
   remove the klee check from `flake.nix` checks; drop README rows.
8. ptrlib: remove `disabled = pythonOlder "3.10"` + the `pythonOlder` arg
   (dead code: no py < 3.10 in nixpkgs).
9. Update version-comment touchpoints (qiling "passes on 26.05"; cvc5 pin
   check against 26.11 cvc5).
10. `build-all` (devshell script): iterate on GCC16 / python3.14 /
    structuredAttrs / cargo-system-libs fallout across all custom packages.
11. `nix flake check` (overlayfs-tools VM test, angr crackme solver test —
    validates z3 5.4.1 with angr 10.0.8 — dynamorio check).
12. `format` (nixfmt/shfmt); final README/index pass; update this file.
13. Report; commit only on explicit approval.
14. **dotfiles: out of scope** (decision 4). Impact to hand over: when
    dotfiles bumps its ngkz input, `pkgs.ngkz.llama-cpp` (calidus llm) is gone
    — user migrates it (e.g. `pkgs.unstable.llama-cpp` 1.0.0 or own recipe).

## Build fallout fixes (steps 10-11) — DONE

First `build-all` pass: 56/64 OK. Fixes:

- **edbgserver, ghidra-cli** (cargo `zstd-sys`): 26.11's `zstd-sys` builds
  against the system zstd → added `pkg-config` + `zstd` to buildInputs.
- **ghidra-rpc, strixec-cli** (`makeWrapper`): 26.11 rejects wrapper args
  packed as one string (`--set PYTHONPATH x y`); split into list items.
- **jadx-ai-mcp**: Maven dep set changed upstream since the pin → regenerated
  `mvnHash` (sha256-fKl6yGp0JpMXqZQ2Qpua3rMf8DRwx0pWTZzsX0fcos0=).
- **qiling → python-fx 0.4.0** (nixpkgs `broken = pythonAtLeast "3.14"`):
  root cause is the antlr 4.13-generated `JSONPathListener.py` ending with
  `del JSONPathParser` (anti-shadowing cleanup). py3.13 evaluated the
  `ctx: JSONPathParser.*` annotations eagerly at def time; py3.14 PEP 649
  lazy annotations resolve after module execution, when the name is deleted →
  NameError during import of pyfx. Override: bypass the gate, strip the two
  `del JSONPathParser` lines (Listener + Visitor), skip fx's own pytest
  (integration tests use `asyncio.get_event_loop()`, removed in 3.14) via
  `dontUsePytestCheck`. qiling imports check passes.
- **jadx-mcp-server** (nixpkgs `fastmcp-slim` marked `broken` when
  `mcp >= 2`; nixpkgs 26.11 ships mcp 2.3.0 which renamed `McpError` →
  `MCPError`): vendored the nixos-26.05 `mcp` 1.26.0 recipe as
  `packages/mcp-1` (its own test failures are pydantic-2.13/pytest-9 drift;
  tests disabled, imports fine) and pinned `fastmcp → fastmcp-slim → mcp-1`.

Result: `build-all` 65/65 OK; `nix flake check` (overlayfs-tools VM, angr
crackme solver on z3 5.4.1, dynamorio) all pass.

## Final state

- `nix fmt` (nixfmt + shfmt) applied.
- Post-format `build-all`: 65/65 OK.
- `nix flake check`: all 3 checks pass (exit 0).
- README: version snippets 26.11; dropped-package rows removed; `mcp-1` row
  added to the LLM table.

## Post-review tweaks

- Dropped `battery-usage-wattmeter` (package dir, `packages/default.nix`
  entry, README row).
- Moved the qiling `python-fx` py3.14 override into
  `packages/qiling/python-fx.nix`.
- Removed the explicit `z3-solver = pkgs.python3Packages.z3-solver` arg to
  angr (callPackage scope resolves it).
- `build-all` scope now 64 packages; qiling/angr rebuild + `nix flake check`
  pass.
