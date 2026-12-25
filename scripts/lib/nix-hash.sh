# Shared hash helpers for packages/*/update.sh.
# shellcheck shell=bash

# Build a derivation whose placeholder hash makes nix report the real hash of
# its fixed-output dependency (source tarball, cargo vendor, npm deps, ...).
#
# Usage: hash=$(build_fixed_output_hash <label> <flake attr>)
#
# Prints the hash. Fails (exit 1) when the build log has no `got:` line, which
# means the build failed for another reason, or when it has more than one,
# which cannot be attributed to a single derivation.
build_fixed_output_hash() {
    local label="$1"
    shift

    local out line
    local -a got=()
    # The `specified:`/`got:` labels are space-padded.
    out=$(nix build --no-link "$@" 2>&1 || true)
    while IFS= read -r line; do
        got+=("${line}")
    done < <(sed -n 's/^[[:space:]]*got:[[:space:]]*\(sha256-[^[:space:]]*\).*$/\1/p' <<<"${out}")

    case ${#got[@]} in
    0)
        echo "${label}: no hash in the nix build output" >&2
        ;;
    1)
        printf '%s\n' "${got[0]}"
        return 0
        ;;
    *)
        echo "${label}: got ${#got[@]} hashes, something went wrong" >&2
        ;;
    esac
    printf '%s\n' "${out}" >&2
    return 1
}
