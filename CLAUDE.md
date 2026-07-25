# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Suprabhat App** (v2.0.0) is a Flutter mobile app for creating morning greeting images. Users pick a background (gallery, camera, built-in asset, or Pexels online search), compose text + emoji stickers over it, apply frames/filters, and share via WhatsApp or other platforms. Target platforms: Android, iOS, Web, Desktop (single codebase). UI labels target Hindi/Gujarati/English users.

## Commands

```bash
flutter pub get          # Install dependencies
flutter analyze          # Static analysis (lints via flutter_lints in analysis_options.yaml)
dart format lib/         # Format code
flutter test             # Run tests (none exist yet; add to test/)
flutter test test/foo_test.dart   # Run a single test file

# Run / build WITH secrets injected (Pexels key + AdMob IDs). Prefer the scripts:
./scripts/run-dev.ps1                       # debug run with secrets.json
./scripts/build-release.ps1                 # obfuscated release APK with secrets

# Equivalent raw commands:
flutter run   --dart-define-from-file=secrets.json
flutter build apk --release --dart-define-from-file=secrets.json --obfuscate --split-debug-info=symbols
```

**Always pass `--dart-define-from-file=secrets.json`** (or use the scripts) — without it the Pexels key and real AdMob IDs are empty and the app falls back to test ad units. Copy `secrets.example.json` → `secrets.json` first (git-ignored). See SECURITY.md.

## Architecture

Screen-based architecture with **no state management library** — all editing state lives in `EditorScreen` via `setState()`.

### Navigation Flow
```
HomeScreen ─┬─→ ImageSourceScreen ──(pushReplacement)──→ EditorScreen ──→ PreviewScreen
            └─→ EditorScreen directly  (Browse Templates / template card → initialTemplate or initialTab: 4)
```
`EditorScreen` is the central state container. It is entered with named constructor params (`initialBgMemory` / `initialBgAsset` / `initialBgNetworkUrl` / `initialBgColor1/2` / `initialTemplate` / `initialTab`) — only one background source is ever active at a time.

### Canvas Element Model (polymorphic)
The canvas holds a `List<CanvasElement>` — an abstract base ([lib/models/canvas_element.dart](lib/models/canvas_element.dart)) with two concrete subclasses:
- `TextElement` ([lib/models/text_element.dart](lib/models/text_element.dart)) — text, font, color, weight, italic, shadow, optional bgColor box
- `StickerElement` ([lib/models/sticker_element.dart](lib/models/sticker_element.dart)) — emoji + baseSize

Every element carries shared transform state: `position` (Offset), `scale`, `rotation`, `isSelected`. All mutations go through immutable copies via `copyWith()`, plus the base-class helpers `withTransform(...)` and `withSelection(...)`. **Always replace the element in the list** rather than mutating: `setState(() => _elements[i] = _elements[i].withTransform(...))`.

### Canvas Layering (Stack order, in [lib/widgets/canvas_area.dart](lib/widgets/canvas_area.dart))
1. Background (memory image / asset / network / gradient fallback), optionally wrapped in `ColorFiltered`
2. Frame PNG overlay (`assets/frames/`) at `frameOpacity`
3. `_CanvasElementWidget` per element (drag + pinch-scale + rotate)

`CanvasArea` is wrapped in a `RepaintBoundary` keyed by `repaintKey` — this is what gets rendered to PNG. The canvas is square (`size = screen width`).

**Element gesture detail:** `_CanvasElementWidget` adds `_kPad` (28px) of transparent padding around content to widen the pinch hit-area, and offsets its `Positioned` by `-_kPad` so visible content stays exactly at `element.position`. A single `onScaleUpdate` handles pan, pinch-scale (clamped 0.25–5.0), and rotation together.

### Editor State & Undo
`_EditorScreenState` holds elements, selection index, active tab, background source, frame index/opacity, and filter values (brightness/contrast/warmth). Undo is a snapshot stack of `List<CanvasElement>` (`_snapshot()` before mutating ops, capped at 20 entries). Note: undo snapshots **elements only** — not background/frame/filter changes.

### Bottom Tab Panels
The toolbar has 5 tabs (`_activeTab`, where `-1` = closed). Each maps to a panel widget in [lib/widgets/panels/](lib/widgets/panels/):
- 0 Text → `TextEditPanel` (edits selected text; shows "Add Text" CTA + dialog when nothing selected)
- 1 Stickers → `StickerPanel` (emoji categories from `StickerData`)
- 2 Frames → `FramePanel`
- 3 Filters → `FilterPanel`
- 4 Templates → `TemplatePanel`

Panel height is hardcoded per-tab in `_panelHeight`.

### Export & Share Flow
`_exportAndPreview()` deselects the active element, then in a post-frame callback calls `RenderRepaintBoundary.toImage(pixelRatio: 3.0)` → PNG bytes → pushes `PreviewScreen(imageBytes:)`. `SaveShareService` ([lib/services/save_share_service.dart](lib/services/save_share_service.dart)) writes bytes to the app documents dir and invokes `share_plus`.

### Services & Utils
- [lib/services/image_service.dart](lib/services/image_service.dart) — `image_picker` gallery/camera (returns `Uint8List`, capped at 1080px / quality 85)
- [lib/services/api_service.dart](lib/services/api_service.dart) — Pexels image search (square orientation, 20/page); `ApiService.isConfigured` gates UI when no key
- [lib/utils/filter_utils.dart](lib/utils/filter_utils.dart) — builds a 5×4 `ColorFilter.matrix` from brightness/contrast/warmth; `isDefault()` skips the filter when untouched
- [lib/utils/constants.dart](lib/utils/constants.dart) — `AppColors`, `AppFonts.options`, `kPresetColors`, `StickerData`, `FrameAssets.paths`, `BackgroundAssets.paths`, and `ApiConfig.pexelsApiKey`
- [lib/utils/templates_data.dart](lib/utils/templates_data.dart) — `kTemplates`; `TemplateText` uses **fractional** `xFraction`/`yFraction` (0–1 of canvas) that `_applyTemplate` multiplies by canvas size to position text

## Monetization & Retention (added for the revenue model)

The business goal is daily-active users (older audience sending morning greetings) monetized via AdMob. Supporting systems:

- **Ads** — [lib/services/ad_service.dart](lib/services/ad_service.dart): `AdConfig` (env-injected IDs, falls back to Google **test** ad units when absent — never serves real ads in dev), `AdService.init()` (called in `main`), `BannerAdWidget` (renders zero-height until loaded; pinned at bottom of Home), and `InterstitialAdService` (singleton, frequency-capped: every 2nd qualifying action + ≥60s apart, preloads next). Interstitial fires via `_withAd(...)` on Share in [preview_screen.dart](lib/screens/preview_screen.dart). AdMob app ID is in `AndroidManifest.xml` (public, not a secret).
- **Daily quote** — [lib/services/quote_service.dart](lib/services/quote_service.dart) loads `assets/data/quotes.json` (offline, hi/gu/en) and `todaysQuote()` is deterministic by calendar day. Shown in the Home "Quote of the Day" card.
- **Daily greeting builder** — `dailyTemplate()` / `todaysGreetingTemplate()` in [templates_data.dart](lib/utils/templates_data.dart) compose today's quote onto a daily-rotating template's colours (auto-picks readable text colour from background luminance).
- **One-tap share** — `EditorScreen(autoExport: true)` renders the initial template then jumps straight to `PreviewScreen` (skips editing). The Quote-of-the-Day card uses this; Back still lands in the editor for tweaks.
- **Notifications** — [lib/services/notification_service.dart](lib/services/notification_service.dart): `flutter_local_notifications` + `timezone`; daily ~7 AM reminder via `zonedSchedule(... matchDateTimeComponents: time)`. Permission requested through a gentle one-time dialog in `HomeScreen` (gated by `StreakService.notifPrompted`). Uses `inexactAllowWhileIdle` (no exact-alarm permission needed).
- **Streak** — [lib/services/streak_service.dart](lib/services/streak_service.dart): `shared_preferences`-backed daily streak. `recordSentToday()` is called on successful Share; `currentStreak`/`sentToday` drive the `_StreakBadge` in the Home header. Streak resets if last send was before yesterday.

`HomeScreen` is now a `StatefulWidget`; its `_go(...)` helper re-`setState`s on return so the streak badge refreshes after sharing.

## Crash Reporting & Analytics (Firebase)

All crash/event logging goes through one facade: `AppLog` in [lib/services/analytics_service.dart](lib/services/analytics_service.dart) (Firebase Core + Crashlytics + Analytics).
- `AppLog.init()` is the **first** thing in `main()`. It boots Firebase and routes `FlutterError.onError` + `PlatformDispatcher.instance.onError` to Crashlytics. It is wrapped in try/catch and platform-gated, so a missing/!mobile Firebase config can never crash the app (e.g. Windows desktop dev runs fine — logging just no-ops).
- **Event/key logging (the "find the place" part):**
  - `AppLog.event(name, params)` → Analytics `logEvent` **and** a Crashlytics breadcrumb, so a crash report shows the trail of actions before it.
  - `AppLog.setKey(k, v)` / `AppLog.screen(name)` → Crashlytics custom keys (searchable context like current screen / language) + Analytics user property / screen_view.
  - `AppLog.error(e, stack, reason:)` → non-fatal `recordError`. Used in the Pexels search and canvas-export catch blocks.
  - `AppLog.testCrash()` exists to verify Crashlytics end-to-end.
- **Instrumented events:** `app_opened`, `home`/`image_source`/`editor`/`preview` screens, `create_greeting_tapped`, `quote_of_day_tapped`, `language_changed`, `notif_opt_in`, `background_chosen{source}`, `pexels_search{query}` + `pexels_search_result`, `text_added`, `sticker_added`, `template_applied`, `export_started`, `image_saved`, `share_tapped`, `share_success{streak}`. Event names avoid Analytics' reserved set; add new ones the same way.
- **Native setup:** `android/app/google-services.json` (package `com.parismitaglobalsolutions.suprabhat_app`, project `suprabhat-321a4`); the `com.google.gms.google-services` + `com.google.firebase.crashlytics` Gradle plugins are declared in `android/settings.gradle.kts` and applied in `android/app/build.gradle.kts`. `Firebase.initializeApp()` needs no `firebase_options.dart` on Android (reads the google-services resources). `google-services.json` is Firebase config (not a code secret), but iOS would need its own `GoogleService-Info.plist` (not yet added).

## Localization (Hindi / Gujarati / English)

Lightweight, no codegen. **Default language is Hindi.**
- [lib/l10n/app_strings.dart](lib/l10n/app_strings.dart) — `kStrings`: `key -> {hi, gu, en}` translation table.
- [lib/services/locale_service.dart](lib/services/locale_service.dart) — `LocaleService.locale` (a `ValueNotifier<String>`, persisted via `shared_preferences`); `tr('key')` resolves the current language (falls back en → key). `main.dart` wraps `MaterialApp` in a `ValueListenableBuilder` on `LocaleService.locale`, so changing language rebuilds the whole app. `localizationsDelegates` use `flutter_localizations` (Global*Localizations) for built-in widgets.
- **Adding a string:** add a key to `kStrings` (all three langs), then use `tr('key')` in the widget. Keep brand "Suprabhat" and emojis untranslated.
- The Home header has a 🌐 language switcher (`_pickLanguage`). The daily quote is language-aware: `QuoteService.todaysQuote(lang: …)` filters `quotes.json` by `lang`.
- **Font note:** UI chrome is Poppins (no Devanagari/Gujarati glyphs), so `ThemeData.textTheme` sets `fontFamilyFallback: ['NotoSans']` (bundled) — Hindi/Gujarati render offline. Canvas text picks `NotoSans` for hi/gu.

## Text rendering note

Canvas text blocks are given an explicit width (`canvasSize * 0.8`, clamped) in `_CanvasElementWidget._buildContent` so left/center/right alignment is visible even on a single line. Because of this, `_applyTemplate` pins template text to `TextAlign.left` to keep authored positions (xFraction = left edge). Editor panels (text/filter/frame) are wrapped in `SingleChildScrollView` to avoid bottom overflow at large text scales.

## Running so secrets load

`.vscode/launch.json` passes `--dart-define-from-file=secrets.json` for all launch modes, so the Pexels key/AdMob IDs load when running from the VS Code Run button (not just the scripts). Without the define, `ApiService.isConfigured` is false and online search shows the "add your key" message.

## Pexels API Key

`ApiConfig.pexelsApiKey` in [lib/utils/constants.dart](lib/utils/constants.dart) is now read from `String.fromEnvironment('PEXELS_API_KEY')` — **no key in source**. Provide it via `secrets.json` + `--dart-define-from-file` (see Commands / SECURITY.md). The previously hardcoded key should be treated as exposed and rotated. When the key is absent, `ApiService.isConfigured` is false and the online-search UI shows a "add your key" message instead of crashing.

## Fonts

`AppFonts.options` offers Poppins, NotoSans, RobotoSlab, Merriweather. Only **NotoSans** (Regular/Bold) is bundled via `pubspec.yaml` for offline Hindi/Gujarati/Unicode support; the others resolve through `google_fonts` (network/cache). UI chrome uses Poppins via `GoogleFonts.poppinsTextTheme()` in [lib/main.dart](lib/main.dart).

## Assets
Declared in `pubspec.yaml`: `assets/backgrounds/` (bg1–bg5) and `assets/frames/` (frame1–frame5). Both `CanvasArea` and the pickers use `errorBuilder` fallbacks, so missing PNGs degrade gracefully rather than crash.

## Theme
Primary `#FF7A00` (orange), Secondary `#FFD54F` (yellow), Background `#FFF8E1` (cream), text `#212121` — all in `AppColors`, wired into Material 3 `ThemeData` in [lib/main.dart](lib/main.dart). App is **portrait-locked**. Note the editor screen itself uses a dark (`grey[900]`) chrome, distinct from the cream app theme.

## Dependencies of Note
`google_fonts`, `image_picker`, `path_provider` + `share_plus`, `permission_handler`, `http` (Pexels), `flutter_colorpicker`.
