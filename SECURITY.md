# Security

## Secrets handling

No API keys live in source code. They are injected at build/run time from a
git-ignored file:

1. Copy the template: `cp secrets.example.json secrets.json`
2. Fill in your real values in `secrets.json` (this file is git-ignored).
3. Run / build with the file:
   - Dev:     `./scripts/run-dev.ps1`  (or `flutter run --dart-define-from-file=secrets.json`)
   - Release: `./scripts/build-release.ps1`  (obfuscated)

In code, secrets are read via `String.fromEnvironment(...)` (see
`lib/utils/constants.dart`).

## What is and isn't a secret

| Value | Secret? | Notes |
|-------|---------|-------|
| Pexels API key | **Yes** | Keep out of source. Rotate if it ever leaks. |
| AdMob **App ID** & **Ad Unit IDs** | No | Public by design; they ship in the app manifest. |
| Obfuscation symbol maps (`/symbols`) | **Yes-ish** | Not a credential, but keep private — they de-obfuscate your release. |

## Honest limitations (read this)

`--dart-define` values are **compiled into the app binary**. Release builds use
`--obfuscate --split-debug-info`, which renames Dart symbols and makes static
analysis harder — but **no client-side obfuscation makes an embedded key fully
unextractable.** A determined attacker who decompiles the APK can recover it.

For the Pexels key (low-risk, read-only, free tier) this client-only posture is
an acceptable tradeoff. If the app ever holds a higher-value secret, the only
real fix is a **backend proxy**: the key stays on a server you control, and the
app calls your server instead of Pexels directly.

## Rotating the previously-committed Pexels key

The key was hardcoded in source before this change. Treat it as exposed:
generate a new one at https://www.pexels.com/api/, put it in `secrets.json`,
and discard the old one.
