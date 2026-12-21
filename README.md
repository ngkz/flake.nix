# flake-nix

[![Nixpkgs 26.11](https://img.shields.io/badge/Nixpkgs-v26.11-blue.svg?style=flat-square&logo=NixOS&logoColor=white)](https://nixos.org)

My custom Nix packages/NixOS modules/Home-Manager modules

## Usage

### Running a package without installation

```bash
nix run github:ngkz/flake.nix#<pkg>
nix shell github:ngkz/flake.nix#<pkg>
```

### Importing this flake

Add `flake-nix` as an input of your flake:

```nix
{
  inputs = {
    ngkz.url = "github:ngkz/flake.nix";
  };
}
```

### Using a overlay

This flake exposes the `overlays.default` overlay, which makes every packages available
as `pkgs.ngkz.<pkg>`.

### Installing packages and modules

NixOS:

```nix
{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    ngkz.url = "github:ngkz/flake.nix";
  };

  outputs =
    { nixpkgs, ngkz, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          ngkz.overlays.default
        ];
      };
    in
    {
      nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ({ pkgs, ... }: {
            environment.systemPackages = [
              pkgs.ngkz.binutils-all
              (pkgs.python3.withPackages (pythonPackages: [
                pkgs.ngkz.ptrlib
              ]))
            ];
          })
        ];
      };
    };
}
```

Python packages (`angr`, `ptrlib`, ...) cannot be `run` or profile-installed as
bare packages. Use `python3.withPackages`.

Standalone nix, imperative way:
```bash
# Install one or more packages
nix profile install github:ngkz/flake.nix#binutils-all

# List installed packages
nix profile list

# Upgrade a package to its latest version
nix profile upgrade binutils-all

# Upgrade all installed packages
nix profile upgrade '.*'

# Remove a package
nix profile remove binutils-all
```

Standalone nix + Home Manager:

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ngkz.url = "github:ngkz/flake.nix";
  };

  outputs =
    { nixpkgs, home-manager, ngkz, ... }: {
      homeConfigurations.myuser = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          overlays = [ ngkz.overlays.default ];
        };
        modules = [
          # Import a flake.nix home modules
          ngkz.homeModules.jadx

          ({ pkgs, ... }: {
            home.packages = [
              pkgs.ngkz.binutils-all
              (pkgs.python3.withPackages (pythonPackages: [
                pkgs.ngkz.ptrlib
              ]))
            ];
          })
        ];
      };
    };
}
```

You can also reference a package directly without the overlay:

```nix
environment.systemPackages = [
  ngkz.packages.x86_64-linux.binutils-all
];
```

### Using NixOS modules

NixOS modules under `nixos/` are exposed as `ngkz.nixosModules.<name>`.

### Using Home Manager modules

Home Manager modules under `home/` are exposed as `ngkz.homeModules.<name>`.

### Development shell

A devshell with helpers (`format`, `update`, `build-all`, `check`, `push-all`,
`repl`) is provided:

```sh
nix develop
```

## Binary cache setup

binutils-all build takes 1hr on Strix Halo. Use this binary cache.

### NixOS

```nix
{
  nix = {
    settings = {
      substituters = [
        "https://ngkz-flake-nix.cachix.org"
        "https://cache.nixos.org"
      ];
      trusted-public-keys = [
        "ngkz-flake-nix.cachix.org-1:6KXIzTL49r2n+vU9+KLxGlFyOUe80iVA2woH5rSFPIU="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
    };
  };
}
```

### Standalone nix

With the Cachix CLI installed:

```sh
cachix use ngkz-flake-nix
```

Or add it manually to `/etc/nix/nix.conf`:

```
substituters = https://ngkz-flake-nix.cachix.org https://cache.nixos.org
trusted-public-keys = ngkz-flake-nix.cachix.org-1:6KXIzTL49r2n+vU9+KLxGlFyOUe80iVA2woH5rSFPIU= cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=
```

## Packages

### Static analysis

| Package            | Description                                                                              |
|--------------------|------------------------------------------------------------------------------------------|
| binutils-all       | Binutils with all targets support, plus gas for every supported target                   |
| avr-ghidra-helpers | ATmega328 extension for Ghidra                                                           |
| de4dot-kant2002    | Open source .NET deobfuscator and unpacker (kant2002 fork)                               |
| ghidra-rpc         | CLI-driven daemon exposing Ghidra reverse engineering capabilities over a Unix socket    |
| ghidra-cli         | Ghidra headless analysis and decompilation CLI                                           |

#### Symbolic Execution

| Package       | Description                                                                   |
|---------------|-------------------------------------------------------------------------------|
| angr          | Powerful and user-friendly binary analysis platform                           |
| angr-data     | Data files for angr (angr dependency)                                         |
| archinfo      | Classes with architecture-specific information (angr dependency)              |
| cle           | CLE Loads Everything — binary loader for angr (angr dependency)               |
| pyvex         | Python interface to libVEX and VEX IR (angr dependency)                       |
| pyxdia        | Extract program information from PDB files (angr dependency)                  |
| cxxheaderparser | Modern C++ header parser (angr dependency, 2.0+)                              |
| uefi-firmware | Various data structures and parsing tools for UEFI firmware (angr dependency) |

### Dynamic analysis
#### Debugger

| Package           | Description                                                                                                         |
|-------------------|---------------------------------------------------------------------------------------------------------------------|
| gef-bata          | Modern experience for GDB with advanced debugging features for exploit developers & reverse engineers (bata24 fork) |
| legacycrypt       | Wrapper to the POSIX crypt library call and associated functionality (gef dependency)                               |
| ghidra-decomp2dbg | Ghidra-Pwndbg/GEF integration, Ghidra extension part                                                                |
| edbgserver        | eBPF-powered GDB server for Linux and Android                                                                       |

#### Dynamic Binary Instrumentation

| Package   | Description                                 |
|-----------|---------------------------------------------|
| dynamorio | DynamoRIO dynamic instrumentation framework |
| qbdi      | QBDI — Quick Binary Dynamic Instrumentation |
| pyqbdi    | Python bindings for QBDI                    |
| qiling    | Advanced binary emulation framework         |
| pin       | Intel PIN dynamic instrumentation framework |

### Penetration Testing

| Package   | Description                                                          |
|-----------|----------------------------------------------------------------------|
| autorecon | Multi-threaded network reconnaissance tool                           |
| dnscat2   | C2 server/client that tunnels data over DNS                          |
| oscanner  | Oracle assessment framework for SID enumeration and password testing |
| tnscmd10g | Oracle TNS listener access tool                                      |

### Embedded & Automotive

| Package               | Description                                                                         |
|-----------------------|-------------------------------------------------------------------------------------|
| caringcaribou         | A friendly automotive security exploration tool for the CAN bus                     |
| umap2                 | USB Host Security Assessment Tool                                                   |
| saleae                | Python library to control a Saleae Logic Analyzer                                   |
| saleae-cli            | CLI utility to automate Saleae Logic software                                       |
| minipro-rs-cli        | Chip programmer for XGecu TL866xx/T48/T56/T76 (Rust rewrite).                       |
| minipro-rs-tui        | TUI chip programmer for XGecu TL866xx/T48/T56/T76 (ratatui).                        |
| minipro-rs-gui        | GUI chip programmer for XGecu TL866xx/T48/T56/T76 (Tauri).                          |
| minipro-rs-udev-rules | Udev rules for unprivileged USB access to the XGecu TL866xx/T48/T56/T76 programmers |

### SMT Solver

| Package     | Description                     |
|-------------|---------------------------------|
| cvc5-python | cvc5 SMT solver Python bindings |

### Misc. Hacking Utilities

| Package          | Description                                                                                     |
|------------------|-------------------------------------------------------------------------------------------------|
| ptrlib           | Python library for CTF players                                                                  |
| e9patch          | Static binary rewriting tool for x86_64 Linux ELF                                               |
| username-anarchy | Username generation tool                                                                        |
| ceccomp          | seccomp filter assembler, disassembler and sandbox inspector (seccomp-tools in C), gef-bata dep |

### LLM

| Package            | Description                                                                           |
|--------------------|---------------------------------------------------------------------------------------|
| pi-coding-agent    | Latest release of Pi coding agent                                                     |
| pi-openrouter-plus | Pi extension for OpenRouter that loads the latest models from OpenRouter in real time |
| jadx-ai-mcp        | JADX MCP, JADX extension part, quality is meh                                         |
| jadx-mcp-server    | JADX MCP, MCP server part, quality is meh                                             |
| mcp-1              | MCP Python SDK 1.26.x, pinned for fastmcp 3.x (nixpkgs mcp 2.x is incompatible)       |

### Virtualization

| Package                | Description                                                         |
|------------------------|---------------------------------------------------------------------|
| crosvm                 | Secure virtual machine monitor for KVM, latest commit               |
| microsandbox           | Local-first microVM runtime for untrusted workloads (libkrun-based)  |
| microsandbox-libkrunfw | Guest kernel bundle that microsandbox microVMs boot                 |
| microsandbox-python    | Python SDK for microsandbox, the `microsandbox` module              |

### Vim

| Package     | Description                   |
|-------------|-------------------------------|
| flygrep-vim | Vim plugin for fast file grep |

### Emacs

| Package  | Description                     |
|----------|---------------------------------|
| ical2org | iCalendar to Org-mode converter |

### CLI

| Package            | Description                           |
|--------------------|---------------------------------------|
| fzf-tab-completion | fzf-based tab completion for zsh/bash |

### GUI

| Package                                   | Description                                    |
|-------------------------------------------|------------------------------------------------|
| adwaita-colors-icon-theme                 | Colorized Adwaita icon theme variants          |
| gnome-ssh-askpass4                        | GNOME SSH askpass helper                       |
| sarasa-term-j-nerd-font                   | Sarasa Gothic Nerd Font                        |
| fcitx5-themes-candlelight                 | Fcitx5 Candlelight theme                       |
| kvantum-libadwaita                        | Qt Libadwaita theme                            |
| skk-dicts-jawiki                          | SKK Wikipedia dictionary                       |
| thunderbird-extension-minimize-on-startup | Thunderbird extension to minimize on startup   |

### GNOME Shell extensions

| Package                | Description                                                                               |
|------------------------|-------------------------------------------------------------------------------------------|
| paperwm                | Tiling window manager with a twist; nixpkgs has v148 (no GNOME 51), carries local patches |
| notification-counter   | Show the number of notifications in the top bar; nixpkgs has v13 (no GNOME 51)            |
| tophat                 | CPU, memory, disk and network activity in the top bar; v24 release predates GNOME 51      |

### Drivers

| Package            | Description                                                                |
|--------------------|----------------------------------------------------------------------------|
| r8152              | Realtek RTL8152/RTL8153 USB Ethernet kernel module                         |
| libfprint          | libfprint with the 2c0a:5816 Realtek MoC fingerprint reader support added  |
| px4_drv            | Unofficial Linux/Windows driver for PLEX PX4/PX5/PX-MLT ISDB-T/S receivers |
| it930x-firmware    | Firmware for PLEX PX4/PX5/PX-MLT series ISDB-T/S receivers                 |
| px4_drv-udev-rules | Udev rules for PLEX PX4/PX5/PX-MLT series ISDB-T/S receivers               |
| strixec-module     | Kernel module exposing MS-S1 MAX EC as /dev/strixec                        |
| strixec-cli        | Fan-curve profile CLI for MS-S1 MAX                                        |
| strixec-gui        | Fan control GUI for Minisforum MS-S1 MAX                                   |

### System Utilities

| Package         | Description                                                        |
|-----------------|--------------------------------------------------------------------|
| overlayfs-tools | Maintenance tools for overlayfs (fsck, vacuum, diff, merge, deref) |

## NixOS Modules

### strixec

Fan control for the Minisforum MS-S1 MAX. With `enable`, the module package is
added to `boot.extraModulePackages`, `strixec` is loaded through
`boot.kernelModules` (creating `/dev/strixec`), the CLI is installed
system-wide and a polkit rule lets `wheel` members apply profiles through
`pkexec` without a password. `gui.enable` additionally installs the GUI with
its desktop launcher. `curve` writes the chosen profile into the EC RAM at
boot, as the firmware falls back to its stock curve on every power cycle.

```nix
{
  imports = [ ngkz.nixosModules.strixec ];

  services.strixec = {
    enable = true;
    curve = "aggressivo";
    gui.enable = true;
  };
}
```

Options:

| Option        | Type                 | Default                                                                                          | Description                                                                                                                                 |
|---------------|----------------------|--------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| enable        | bool                 | `false`                                                                                          | Load the `strixec` kernel module, install the CLI and register the polkit rule                                                              |
| curve         | nullOr (enum profile)| `null`                                                                                           | Fan curve applied at boot by `strixec-curve.service`. One of `ultrasilenzioso`, `silenzioso`, `leggero`, `bilanciato`, `aggressivo`, `stock`|
| cli.package   | package              | `pkgs.ngkz.strixec-cli`                                                                          | Package providing `strixec-setcurve` and `strixec-findfan`                                                                                  |
| gui.enable    | bool                 | `false`                                                                                          | Install the GUI package and its desktop launcher                                                                                            |
| gui.package   | package              | `pkgs.ngkz.strixec-gui.override { strixec-cli = cfg.cli.package; }`                              | GUI package. The default re-points it at `cli.package`, as the CLI path is baked into the GUI                                               |
| module.package| package              | `pkgs.callPackage ../packages/strixec/module.nix { linuxPackages = config.boot.kernelPackages; }`| Package providing `strixec.ko` for the booted kernel                                                                                        |

## Home Manager Modules

### ghidra

Configure Ghidra extensions, custom keybindings, preferences, and tool options.

```nix
{
  imports = [ ngkz.homeModules.ghidra ];

  programs.ghidra = {
    enable = true;
    enableHiDPIHack = true;
    enableRPC = true;
    extensions = p: with pkgs.ngkz; [
      p.ghidra-delinker-extension
      avr-ghidra-helpers
      ghidra-decomp2dbg
    ];
    idaKeybindings = true;
    preferences = {
      Theme = "Class\\:generic.theme.builtin.FlatDarkTheme";
      SHOW_TIPS = "false";
      USER_AGREEMENT = "ACCEPT";
    };
    toolOptions = {
      code_browser = ''
        <CATEGORY NAME="Listing Fields">
            <STATE NAME="Bytes Field.Maximum Lines To Display" TYPE="int" VALUE="1" />
            <ENUM NAME="Cursor Text Highlight.Mouse Button To Activate" TYPE="enum" CLASS="ghidra.GhidraOptions$CURSOR_MOUSE_BUTTON_NAMES" VALUE="LEFT" />
        </CATEGORY>
      '';
    };
  };
}
```

Options:

| Option          | Type                    | Default       | Description                                                                                                          |
|-----------------|-------------------------|---------------|----------------------------------------------------------------------------------------------------------------------|
| enable          | bool                    | `false`       | Whether to enable Ghidra                                                                                             |
| package         | package                 | `pkgs.ghidra` | Ghidra package to use                                                                                                |
| enableHiDPIHack | bool                    | `false`       | Scale Ghidra GUI automatically                                                                                       |
| enableRPC       | bool                    | `false`       | Enable ghidra-rpc CLI                                                                                                |
| extensions      | functionTo (listOf pkg) | `_: []`       | Function passed to the selected package's `withExtensions` that returns a list of Ghidra extensions                  |
| idaKeybindings  | bool                    | `false`       | Apply the IDA-style key bindings to the code browser tool                                                            |
| keybindings     | attrsOf path            | `{}`          | Path to a `.kbxml` keybindings file per tool. Valid keys: `code_browser`, `debugger`, `emulator`, `version_tracking` |
| preferences     | attrsOf str             | `{}`          | Ghidra preferences merged to `~/.config/ghidra/<VERSION>/preferences`                                                |
| toolOptions     | attrsOf str             | `{}`          | Tool options merged to `~/.config/ghidra/<VERSION>/tools/<TOOL>.tcd`.                                                |

### jadx

Configure JADX GUI settings and manage plugins.

```nix
{
  imports = [ ngkz.homeModules.jadx ];

  programs.jadx = {
    enable = true;
    enableHiDPIHack = true;
    guiSettings = {
      editorTheme = "RSTA:monokai";
      lafTheme = "FlatLaf Dark";
      autoStartJobs = true;
      showInconsistentCode = true;
      smaliFontStr = "Monospaced/plain/12";
      codeFontStr = "Monospaced/plain/12";
      deobfuscationOn = true;
    };
    plugins = [
      "file:${pkgs.ngkz.jadx-ai-mcp}/share/java/jadx-ai-mcp-${pkgs.ngkz.jadx-ai-mcp.version}.jar"
    ];
  };
}
```

Options:

| Option          | Type       | Default     | Description                                                                                                         |
|-----------------|------------|-------------|---------------------------------------------------------------------------------------------------------------------|
| enable          | bool       | `false`     | Whether to enable JADX                                                                                              |
| package         | package    | `pkgs.jadx` | JADX package to use                                                                                                 |
| enableHiDPIHack | bool       | `false`     | Scale JADX GUI automatically                                                                                        |
| guiSettings     | attrs      | `{}`        | JADX GUI settings merged to `~/.config/jadx/gui.json`.                                                              |
| plugins         | listOf str | `[]`        | List of JADX plugins to install. Each entry is a locationId (e.g. `github:owner/repo` or `file:path/to/plugin.jar`) |
