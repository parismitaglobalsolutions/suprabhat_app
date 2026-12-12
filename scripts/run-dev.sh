#!/usr/bin/env bash
# Run the app in debug with secrets injected from the git-ignored secrets.json.
# Mac/Linux sibling of run-dev.ps1 (same steps).
# Usage:  ./scripts/run-dev.sh [--dry-run] [extra flutter run args...]
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"

dry_run=0
if [[ "${1:-}" == "--dry-run" ]]; then dry_run=1; shift; fi

if [[ ! -f "$root/secrets.json" ]]; then
    echo "ERROR: secrets.json not found. Copy secrets.example.json to secrets.json and fill in your keys." >&2
    exit 1
fi

cmd=(flutter run --dart-define-from-file=secrets.json "$@")
cd "$root"
if (( dry_run )); then
    echo "[dry-run] in $root: ${cmd[*]}"
    exit 0
fi
"${cmd[@]}"
