#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

# RUSTSEC-2024-0429 is fixed in the verified GLib backport required by GTK3.
bash scripts/verify_patched_glib.sh

# RUSTSEC-2026-0462 affects rmcp's optional Streamable HTTP client transports.
# Check every workspace feature and platform, including test dependencies.
rmcp_features="$(cargo tree --locked --workspace --all-features --target all --edges features --prefix none --invert rmcp)"
if [[ "${rmcp_features%%$'\n'*}" != 'rmcp v1.7.0' ]]; then
    echo 'Review RUSTSEC-2026-0462 applicability for the resolved rmcp release.' >&2
    exit 1
fi
if [[ "$rmcp_features" == *'rmcp feature "transport-streamable-http-client'* ]]; then
    echo 'RUSTSEC-2026-0462 applies: rmcp Streamable HTTP client transport is enabled.' >&2
    exit 1
fi
echo 'Verified that rmcp Streamable HTTP client transports are disabled.'

cargo audit --deny unsound --ignore RUSTSEC-2024-0429 --ignore RUSTSEC-2026-0462 "$@"
