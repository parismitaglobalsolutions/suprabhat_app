#!/usr/bin/env bash
# Build an obfuscated release Android App Bundle (AAB) for the Play Store.
# Mac/Linux sibling of build-release-aab.ps1 (same steps).
#
# AAB is what Google Play Console accepts -- it lets Play generate device-
# specific APKs (smaller downloads). Use scripts/build-release.sh to make
# a local APK for sideloading instead.
#
# Output:  build/app/outputs/bundle/release/app-release.aab
# Symbols: ./symbols/  (KEEP PRIVATE -- needed to de-obfuscate crash traces)
# NOTE: this OVERWRITES ./symbols. Back up the symbols of the last store release first.
#
# Usage:   ./scripts/build-release-aab.sh [--dry-run]
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"

dry_run=0
if [[ "${1:-}" == "--dry-run" ]]; then dry_run=1; fi

if [[ ! -f "$root/secrets.json" ]]; then
    echo "ERROR: secrets.json not found. Copy secrets.example.json to secrets.json and fill in your keys." >&2
    exit 1
fi

if [[ ! -f "$root/android/key.properties" ]]; then
    echo "WARNING: android/key.properties not found. The AAB will be signed with the DEBUG keystore, which Play Console will reject. Copy android/key.properties.template to android/key.properties, generate your upload keystore, and fill in the four values before uploading." >&2
fi

cmd=(flutter build appbundle --release
    --dart-define-from-file=secrets.json
    --obfuscate
    --split-debug-info=symbols)
cd "$root"
if (( dry_run )); then
    echo "[dry-run] in $root: ${cmd[*]}"
    exit 0
fi
"${cmd[@]}"

aab="build/app/outputs/bundle/release/app-release.aab"
if [[ -f "$aab" ]]; then
    size_mb=$(awk -v b="$(stat -f%z "$aab" 2>/dev/null || stat -c%s "$aab")" 'BEGIN{printf "%.1f", b/1048576}')
    echo
    echo "Built $aab ($size_mb MB)"
    echo "Upload this file in Play Console > Release > Production > New release."
    echo "Keep the ./symbols folder private. You need it to de-obfuscate Crashlytics traces."
else
    echo "ERROR: Build finished but $aab was not produced." >&2
    exit 1
fi
