---
description: nixpkgs upgrade workflow
---
Record progress to `upgrade-to-<LATEST_STABLE_VERSION>.md` as you go, every step

1. Make plan for upgrade.
  - Do not edit the code before approval
  - Determine what needs to be done to upgrade and break down into actionable steps.
  - Ask me clarifying questions if needed
  - Update badge in README.md to the latest stable release.
  - Update nixpkgs and home-manager branch in flake.nix to the latest stable release.
  - Check and handle breaking changes. Read these sources:
    - Entries affects this config from these release notes:
      - NixOS latest stable release notes (https://nixos.org/manual/nixos/stable/release-notes)
      - nixpkgs latest stable release notes (https://nixos.org/manual/nixpkgs/stable/release-notes)
      - home-manager latest stable release notes (https://nix-community.github.io/home-manager/release-notes.xhtml)
    - State version changes from current version to latest stable affects this config:
      `cd ~/misc/nixpkgs && git checkout nixos-<LATEST_STABLE_VERSION> && rg -C5 "stateVersion.*(<CURRENT_VERSION>|<LATEST_STABLE_VERSION>)"`
      `cd ~/misc/home-manager && git checkout release-<LATEST_STABLE_VERSION> && rg -C5 "stateVersion.*(<CURRENT_VERSION>|<LATEST_STABLE_VERSION>)"`
  - Remove obsolete version checks
    - Example: we don't need `lib.mkIf (lib.versionOlder config.boot.kernelPackages.kernel "6.18") (` if pkgs.linux.version (default kernel version) is >=6.18
    - Check version with: `https://search.nixos.org/packages?channel=<VERSION>&query=<PACKAGE_NAME>`
  - Switch unstable packages to stable if it can:
    1. Find reference to `pkgs.unstable`.
    2. If new nixpkgs has the package but old nixpkgs doesn't, switch to `pkgs` (new nixpkgs)
      - Check package existence by: `https://search.nixos.org/packages?channel=<NIXPKGS VERSION>&query=<PACKAGE_NAME>`
    3. If both old and new nixpkgs has the package, ask me which one to use
  - Find `TODO|XXX|FIXME` and remove obsolete workarounds
    - If it points to bug tracker, fetch page and remove the code if the bug is fixed
    - If it says remove the code after upgrade, remove it
  - Drop `packages/` vendored/custom packages obsoleted by new release:
    - If new nixpkgs and `packages/` has the same name package, ask me whether drop the custom package or not.
      - Don't forget removing `packages/<package name>`, removing references from `packages/default.nix`, and switch `pkgs.ngkz.<package name>` custom package reference `pkgs.<package name>`

2. Show the plan and ask me for approval
  - If I ask to change the plan, update it and show the whole plan again
  - Don't execute the plan without explicit approval
  Format:
  ```
  # Upgrade plan
  ## Relevant release notes
  ### High impact
  - ...

  ### Low impact
  - ...

  ## Obsolete workarounds to remove
  - <Obsolete workarounds/version checks/unstable package usages>
  - ...

  ## Other breaking changes
  - ...

  ## Kept TODO/XXX/FIXMEs
  - ...

  ## Plan
  1. <Actionable upgrade steps>
  2. ...
  ```

3. Make it pass `build-all` and `nix flake check`. Fix all nix evaluation/deprecation warnings.
