{ ... }@inputs:
rec {
  default = packages;

  packages = final: prev: {
    # make flake packages accessible through pkgs.ngkz.package
    ngkz = import ./packages {
      pkgs = final;
      inherit inputs;
    };
  };
}
