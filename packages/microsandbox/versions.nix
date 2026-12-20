# Single source of truth for the microsandbox release, its firmware, and their hashes
{
  version = "0.8.7";

  srcHash = "sha256-5KtgvQYHy8EJV2J4J+9KjgxzmlqCxPL5O35y0C2cDKs=";
  cargoHash = "sha256-V6wzCJkErcXsG/w9E2KV3/8sA8YeeOYAWEVft52QA9A=";

  # Firmware microsandbox boots its guests with. The fork pins the kernel, ABI and
  # full version in its Makefile; the rev is the commit its v0.8.7 asset was built from.
  libkrunfw = {
    version = "5.6.1";
    abi = "5";
    kernelVersion = "6.12.118";
    rev = "d2d271f9699f5b47f090c3717958d5479bc5762d";
    hash = "sha256-06mjpluKJWFbrc+1HGCg1PPNuDJNgh2hTurzCGigyTs=";
    kernelHash = "sha256-dO8ClRQj4bpL2V4r5vA0rbjEe2CcsBD8Pu895lV4gAs=";
  };
}
