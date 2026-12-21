{ pkgs, inputs }:
rec {
  sarasa-term-j-nerd-font = pkgs.callPackage ./sarasa-term-j-nerd-font { };
  flygrep-vim = pkgs.callPackage ./flygrep-vim { };
  ical2org = pkgs.callPackage ./ical2org { };
  avr-ghidra-helpers = pkgs.callPackage ./avr-ghidra-helpers { };
  edbgserver = pkgs.callPackage ./edbgserver { };
  skk-dicts-jawiki = pkgs.callPackage ./skk-dicts-jawiki { };
  fcitx5-themes-candlelight = pkgs.callPackage ./fcitx5-themes-candlelight { };
  gnome-ssh-askpass4 = pkgs.callPackage ./gnome-ssh-askpass4.nix { };
  # Vendored GNOME Shell extensions: nixpkgs versions do not declare GNOME 51
  paperwm = pkgs.callPackage ./paperwm { };
  notification-counter = pkgs.callPackage ./notification-counter { };
  tophat = pkgs.callPackage ./tophat { };
  thunderbird-extension-minimize-on-startup =
    pkgs.callPackage ./thunderbird-extension-minimize-on-startup
      { };
  pi-coding-agent = pkgs.callPackage ./pi-coding-agent { };
  caringcaribou = pkgs.python3Packages.callPackage ./caringcaribou { };
  qiling = pkgs.python3Packages.callPackage ./qiling {
    python-fx = pkgs.callPackage ./qiling/python-fx.nix { };
  };
  saleae = pkgs.python3Packages.callPackage ./saleae { };
  saleae-cli = pkgs.python3Packages.callPackage ./saleae-cli {
    inherit saleae;
  };
  cvc5-python = pkgs.python3Packages.callPackage ./cvc5-python {
    cvc5 = pkgs.cvc5;
  };

  kvantum-libadwaita = pkgs.callPackage ./kvantum-libadwaita { };
  fzf-tab-completion = pkgs.callPackage ./fzf-tab-completion { };
  overlayfs-tools = pkgs.callPackage ./overlayfs-tools { };
  jadx-ai-mcp = pkgs.callPackage ./jadx-ai-mcp { };
  # nixpkgs 26.11 mcp 2.x renamed McpError → MCPError; fastmcp 3.4.7 is
  # marked broken against it, so pin mcp 1.26.0 (nixos-26.05 recipe)
  mcp-1 = (pkgs.python3Packages.callPackage ./mcp-1 { }).overridePythonAttrs (
    final: prev: {
      # test failures from pydantic 2.13 / pytest 9 drift, imports are fine
      doCheck = false;
      dontUsePytestCheck = 1;
    }
  );
  jadx-mcp-server = pkgs.python3Packages.callPackage ./jadx-mcp-server {
    fastmcp = pkgs.python3Packages.fastmcp.override {
      fastmcp-slim = pkgs.python3Packages.fastmcp-slim.override { mcp = mcp-1; };
    };
  };
  r8152 = pkgs.callPackage ./r8152 { };
  ghidra-cli = pkgs.callPackage ./ghidra-cli { };
  microsandbox-libkrunfw = pkgs.callPackage ./microsandbox/libkrunfw.nix { };
  microsandbox = pkgs.callPackage ./microsandbox {
    libkrunfw = microsandbox-libkrunfw;
  };
  # The `microsandbox` Python module, an extension over the same runtime the CLI ships
  microsandbox-python = pkgs.python3Packages.callPackage ./microsandbox/python.nix {
    microsandbox = microsandbox;
    libkrunfw = microsandbox-libkrunfw;
    # python3Packages.zstd is the pyzstd binding, not the C library
    zstd = pkgs.zstd;
    # not in the python package set
    cacert = pkgs.cacert;
  };
  ghidra-decomp2dbg = pkgs.callPackage ./ghidra-decomp2dbg { };
  ghidra-rpc = pkgs.python3Packages.callPackage ./ghidra-rpc {
    ghidra = pkgs.ghidra;
  };
  pi-openrouter-plus = pkgs.callPackage ./pi-openrouter-plus { };
  ptrlib = pkgs.python3Packages.callPackage ./ptrlib { };
  qbdi = pkgs.callPackage ./qbdi { };
  pyqbdi = pkgs.python3Packages.callPackage ./pyqbdi { };
  gef-bata = pkgs.callPackage ./gef-bata {
    inherit angr binutils-all ceccomp;
  };
  legacycrypt = pkgs.python3Packages.callPackage ./legacycrypt { };
  crosvm = pkgs.callPackage ./crosvm { };
  de4dot-kant2002 = pkgs.callPackage ./de4dot-kant2002 { };
  pin = pkgs.callPackage ./pin { };
  binutils-all = pkgs.callPackage ./binutils-all { };
  e9patch = pkgs.callPackage ./e9patch { };
  ceccomp = pkgs.callPackage ./ceccomp {
    kernel = pkgs.linuxPackages.kernel;
  };
  dynamorio = pkgs.callPackage ./dynamorio { };
  username-anarchy = pkgs.callPackage ./username-anarchy { };
  dnscat2 = pkgs.callPackage ./dnscat2 { };
  autorecon = pkgs.python3Packages.callPackage ./autorecon {
    inherit oscanner tnscmd10g;
    redis = pkgs.redis;
  };
  oscanner = pkgs.callPackage ./oscanner { };
  tnscmd10g = pkgs.callPackage ./tnscmd10g { };
  angr-data = pkgs.python3Packages.callPackage ./angr-data { };
  archinfo = pkgs.python3Packages.callPackage ./archinfo { };
  pyvex = pkgs.python3Packages.callPackage ./pyvex { };
  uefi-firmware = pkgs.python3Packages.callPackage ./uefi-firmware { };
  adwaita-colors-icon-theme = pkgs.callPackage ./adwaita-colors-icon-theme { };
  umap2 = pkgs.callPackage ./umap2 { };
  pyxdia = pkgs.python3Packages.callPackage ./pyxdia { };
  cle = pkgs.python3Packages.callPackage ./cle {
    inherit
      archinfo
      pyvex
      pyxdia
      uefi-firmware
      ;
  };
  cxxheaderparser = pkgs.python3Packages.callPackage ./cxxheaderparser { };
  angr = pkgs.python3Packages.callPackage ./angr {
    inherit
      angr-data
      archinfo
      cle
      pyvex
      cxxheaderparser
      ;
  };
  minipro-rs-cli = pkgs.callPackage ./minipro-rs/cli.nix { };
  minipro-rs-udev-rules = pkgs.callPackage ./minipro-rs/udev.nix { };
  minipro-rs-tui = pkgs.callPackage ./minipro-rs/tui.nix { };
  minipro-rs-gui = pkgs.callPackage ./minipro-rs/gui.nix { };
  strixec-module = pkgs.callPackage ./strixec/module.nix { };
  strixec-cli = pkgs.callPackage ./strixec/cli.nix { };
  strixec-gui = pkgs.callPackage ./strixec/gui.nix {
    inherit strixec-cli;
  };
  it930x-firmware = pkgs.callPackage ./px4_drv/firmware.nix { };
  px4_drv-udev-rules = pkgs.callPackage ./px4_drv/udev.nix { };
  px4_drv = pkgs.callPackage ./px4_drv/module.nix { };
  # libfprint with the 2c0a:5816 Realtek MoC fingerprint reader added to the
  # realtek driver, on top of upstream MR 703
  libfprint = pkgs.callPackage ./libfprint { };
}
