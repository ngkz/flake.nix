#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/scripts/lib/nix-hash.sh"

cd "$(dirname "${BASH_SOURCE[0]}")"

pname=fcitx5-themes-candlelight
owner=thep0y
repo=$pname

current=$(nix eval --no-warn-dirty --raw "../..#${pname}.rev")
commit=$(gh api "repos/$owner/$repo/commits/main")
latest=$(jq -r .sha <<<"$commit")

if [[ $current == "$latest" ]]; then
    echo "$pname is up-to-date: $latest"
    exit 0
fi

sed -i "s|rev = \".*\"|rev = \"$latest\"|" default.nix
newhash=$(build_fixed_output_hash "$pname" "../..#${pname}")
sed -i "s|sha256 = \".*\"|sha256 = \"$newhash\"|" default.nix

echo "$pname updated: $current -> $latest"
