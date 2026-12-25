#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

pname=microsandbox
owner=superradcompany
repo=microsandbox
fw_repo=libkrunfw
fw_branch=krunfw
placeholder=sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=

current=$(sed -n 's/^  version = "\([^"]*\)";/\1/p' versions.nix)
latest_tag=$(gh api "repos/$owner/$repo/releases/latest" --jq '.tag_name')
latest=${latest_tag#v}

if [[ $current == "$latest" ]]; then
    echo "$pname is up-to-date: $latest"
    exit 0
fi

# The firmware version the CLI expects is pinned in its source
want_fw_version=$(curl -sfL \
    "https://raw.githubusercontent.com/$owner/$repo/$latest_tag/crates/utils/lib/lib.rs" |
    sed -n 's/.*LIBKRUNFW_VERSION: &str = "\([^"]*\)".*/\1/p')
if [[ -z $want_fw_version ]]; then
    echo "$pname: failed to extract LIBKRUNFW_VERSION from $latest_tag" >&2
    exit 1
fi

# The fork pins its version and kernel in the Makefile. Its release tags lag behind,
# so the branch tip is the ref its assets are built from.
fw_rev=$(gh api "repos/$owner/$fw_repo/commits/$fw_branch" --jq '.sha')
fw_makefile=$(curl -sfL \
    "https://raw.githubusercontent.com/$owner/$fw_repo/$fw_rev/Makefile")
fw_version=$(sed -n 's/^FULL_VERSION = \([^ ]*\).*/\1/p' <<<"$fw_makefile")
fw_abi=$(sed -n 's/^ABI_VERSION = \([^ ]*\).*/\1/p' <<<"$fw_makefile")
fw_kernel_version=$(sed -n 's/^KERNEL_VERSION = linux-\([^ ]*\).*/\1/p' <<<"$fw_makefile")

if [[ $fw_version != "$want_fw_version" ]]; then
    echo "$pname: $fw_repo $fw_branch is $fw_version, $latest_tag needs $want_fw_version" >&2
    echo "Find the commit pinning FULL_VERSION = $want_fw_version and set libkrunfw.rev" >&2
    exit 1
fi

src_hash=$(nix-prefetch-github --json "$owner" "$repo" --rev "$latest_tag" | jq -er .hash)
fw_hash=$(nix-prefetch-github --json "$owner" "$fw_repo" --rev "$fw_rev" | jq -er .hash)
fw_kernel_hash=$(nix hash convert --hash-algo sha256 --to sri "$(
    nix-prefetch-url \
        "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$fw_kernel_version.tar.gz" 2>&1 |
        tail -1
)")

sed -i "s|^  version = \".*\";|  version = \"$latest\";|" versions.nix
sed -i "s|^  srcHash = \".*\";|  srcHash = \"$src_hash\";|" versions.nix
sed -i "s|^  cargoHash = \".*\";|  cargoHash = \"$placeholder\";|" versions.nix
sed -i "s|^    version = \".*\";|    version = \"$fw_version\";|" versions.nix
sed -i "s|^    abi = \".*\";|    abi = \"$fw_abi\";|" versions.nix
sed -i "s|^    kernelVersion = \".*\";|    kernelVersion = \"$fw_kernel_version\";|" versions.nix
sed -i "s|^    rev = \".*\";|    rev = \"$fw_rev\";|" versions.nix
sed -i "s|^    hash = \".*\";|    hash = \"$fw_hash\";|" versions.nix
sed -i "s|^    kernelHash = \".*\";|    kernelHash = \"$fw_kernel_hash\";|" versions.nix

# The placeholder makes the vendor fixed-output derivation report the real hash
build_output=$(nix build --no-link "../..#$pname" 2>&1 || true)
cargo_hash=$(sed -n 's/^[[:space:]]*got:[[:space:]]*\(sha256-[^[:space:]]*\).*$/\1/p' <<<"$build_output")

if [[ -z $cargo_hash ]]; then
    echo "$pname: cargo hash not found in nix build output" >&2
    printf '%s\n' "$build_output" >&2
    exit 1
fi

sed -i "s|^  cargoHash = \".*\";|  cargoHash = \"$cargo_hash\";|" versions.nix

nix build --no-link "../..#$pname"

echo "$pname updated: $current -> $latest (libkrunfw $fw_version, kernel $fw_kernel_version)"
