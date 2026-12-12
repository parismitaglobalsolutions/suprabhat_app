#!/usr/bin/env bash
# Build an obfuscated release APK with secrets injected.
# Mac/Linux sibling of build-release.ps1 (same steps).
# Obfuscation (--obfuscate) renames Dart symbols; --split-debug-info writes the
# de-obfuscation map to ./symbols (git-ignored) so you can still read crash traces.
# NOTE: this OVERWRITES ./symbols. Back up the symbols of the last store release first.
# Usage:  ./scripts/build-release.sh [--dry-run]
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"

dry_run=0
if [[ "${1:-}" == "--dry-run" ]]; then dry_run=1; fi

if [[ ! -f "$root/secrets.json" ]]; then
    echo "ERROR: secrets.json not found. Copy secrets.example.json to secrets.json and fill in your keys." >&2
    exit 1
fi

cmd=(flutter build apk --release
    --dart-define-from-file=secrets.json
    --obfuscate
    --split-debug-info=symbols)
cd "$root"
if (( dry_run )); then
    echo "[dry-run] in $root: ${cmd[*]}"
    exit 0
fi
"${cmd[@]}"
echo
echo "Done. APK in build/app/outputs/flutter-apk/. Keep the ./symbols folder private."
