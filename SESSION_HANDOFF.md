# Session Handoff — Suprabhat App

Snapshot of work done with Claude Code so any future session (Claude Code **or**
Claude Desktop) can continue. Architecture details live in [CLAUDE.md](CLAUDE.md);
this file is the "what we did / what's left" summary.

## What this app is
Flutter morning-greeting maker for an **older Hindi/Gujarati/English audience**.
Business goal: **daily-active users monetized via AdMob**. Default language Hindi.

## Built so far (all compiling; `flutter analyze` clean; debug APK builds)
1. **Security** — no keys in source. Injected via `--dart-define-from-file=secrets.json`
   (git-ignored). `secrets.example.json` is the committed template (placeholders only).
   Release build script obfuscates. See [SECURITY.md](SECURITY.md).
2. **AdMob** — banner on Home + frequency-capped interstitial on Share. Google **test**
   IDs by default ([lib/services/ad_service.dart](lib/services/ad_service.dart)).
3. **Daily content** — offline `assets/data/quotes.json` (hi/gu/en), deterministic
   "Quote of the Day", daily-rotating greeting builder.
4. **Retention** — daily ~7 AM local notification (gentle opt-in) + on-device streak badge.
5. **One-tap share** — Quote-of-the-Day card renders today's greeting straight to share.
6. **Localization** — Hindi/Gujarati/English, 🌐 switcher on Home, `tr('key')` +
   `kStrings`. Default Hindi. NotoSans bundled for offline Devanagari/Gujarati.
7. **Bug fixes** — editor panel bottom-overflow (scroll views), text left/center/right
   alignment (text blocks given real width), Pexels key loads via `.vscode/launch.json`.
8. **Crash/analytics** — Firebase Crashlytics + Analytics via `AppLog`
   ([lib/services/analytics_service.dart](lib/services/analytics_service.dart)); events +
   custom keys instrumented across screens. Debug-only "Test Crash" button on Home.

## How to run (so keys load)
- VS Code: pick **"Suprabhat (debug, secrets)"** run config (see `.vscode/launch.json`).
- Android Studio: Run → Edit Configurations → **Additional run args** →
  `--dart-define-from-file=secrets.json`.
- CLI: `./scripts/run-dev.ps1` or `flutter run --dart-define-from-file=secrets.json`.
- First create your `secrets.json` from `secrets.example.json` and add the real Pexels key.

## Pending / TODO (not done yet)
- [ ] **Replace AdMob test IDs with real ones** (your AdMob account): unit IDs in
      `secrets.json`, App ID in `android/app/src/main/AndroidManifest.xml`.
- [ ] **Rotate the old Pexels key** (it was hardcoded in source earlier — treat as exposed).
- [ ] **Release signing config** — `android/app/build.gradle.kts` still signs release with
      debug keys (`// TODO`). Needed before Play Store.
- [ ] **iOS Firebase** — add `GoogleService-Info.plist` if targeting iOS.
- [ ] **Native-speaker proofread** of hi/gu strings in `lib/l10n/app_strings.dart`.
- [ ] Remove the debug "Test Crash" button before release (auto-hidden in release via
      `kDebugMode`, but worth deleting).
- [ ] Verify Crashlytics end-to-end: tap Test Crash → reopen app → check Firebase console
      (project `suprabhat-321a4`).

## Known environment issue
Project sits under **OneDrive**; OneDrive/Android Studio lock files in `build/` and cause
random Gradle failures (`mode 644` / `zip entry` errors). Fix: close Android Studio before
CLI builds, or move the project to a non-OneDrive path (e.g. `C:\dev\suprabhat_app`).
The code is fine — these are environment problems.
