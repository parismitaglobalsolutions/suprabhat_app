# CLAUDE.md

This file guides Claude Code (claude.ai/code) in this repo. It reflects
**v1.0.1+2** — the build currently in Play Store review. Development moved
from Windows to the **Mac** on 2026-12-12 (see "Environment (Mac)" below).

## Project overview

**Suprabhat** — a Flutter Android app that lets older Hindi/Gujarati/English
users create and share morning greeting images. Users pick a background
(system Photo Picker, camera, or Pexels search), compose text + emoji
stickers over it, apply decorative Pexels frames, and share via WhatsApp or
save to the device gallery. Business goal: daily-active users monetised via
AdMob. Default language is **Hindi**.

Package: `com.parismitaglobalsolutions.suprabhat_app`. Android-only for now
(ios/ exists as bare Flutter scaffold but is not configured).

## Commands

```bash
flutter pub get                               # Install dependencies
flutter analyze                               # Static analysis (flutter_lints)
dart format lib/                              # Format code

# Debug / release with secrets injected. Prefer the scripts:
./scripts/run-dev.sh                          # debug run, secrets.json loaded
./scripts/build-release.sh                    # obfuscated release APK
./scripts/build-release-aab.sh                # obfuscated release AAB (Play upload)
# Each .sh takes --dry-run (prints the flutter command, builds nothing).
```

The `.ps1` siblings do the same on Windows; keep both in step if a
script changes. VS Code's `.vscode/launch.json` already passes
`--dart-define-from-file=secrets.json` (relative path, works on both).

**Always pass `--dart-define-from-file=secrets.json`** (or use the scripts) —
without it the Pexels key and real AdMob IDs are empty. Copy
`secrets.example.json` → `secrets.json` (git-ignored) and fill it in first.
See [SECURITY.md](SECURITY.md).

## Navigation flow

```
SplashScreen (animated 1.6s)
  └→ MaintenanceGate
       └→ HomeScreen ─┬─→ ImageSourceScreen ──(pushReplacement)──→ EditorScreen ──→ PreviewScreen
                      └─→ EditorScreen directly (templates strip / Browse Templates)
```

`MaintenanceGate` wraps `HomeScreen` and swaps to `MaintenanceScreen` the
moment `RemoteConfigService.maintenanceMode` flips true — no app restart
needed.

## Architecture (no state-management library)

`EditorScreen` is the central state container; all editing state lives in
its `State` via `setState()`. It is entered with named constructor params
(`initialBgMemory` / `initialBgAsset` / `initialBgNetworkUrl` /
`initialBgColor1/2` / `initialTemplate` / `initialTab` / `autoExport`) —
only one background source is ever active at a time.

### Canvas element model (polymorphic)

The canvas holds a `List<CanvasElement>` — an abstract base
([lib/models/canvas_element.dart](lib/models/canvas_element.dart)) with two
concrete subclasses:

- `TextElement` ([lib/models/text_element.dart](lib/models/text_element.dart))
  — text, font, color, weight, italic, shadow, optional bgColor box
- `StickerElement` ([lib/models/sticker_element.dart](lib/models/sticker_element.dart))
  — emoji + baseSize

Every element carries shared transform state: `position` (Offset), `scale`,
`rotation`, `isSelected`. All mutations go through immutable copies via
`copyWith()`. **Always replace the element in the list** rather than
mutating: `setState(() => _elements[i] = _elements[i].withTransform(...))`.

**Type-covariance gotcha:** `_elements` is declared `List<CanvasElement>`
but Dart's covariance lets a `.map((tt) => TextElement(...)).toList()` land
there and silently narrow the runtime type to `List<TextElement>`. Later
`_elements.add(StickerElement(...))` then throws. `_applyTemplate` uses
`.map<CanvasElement>(...)` to keep the list element-type wide.

### Canvas layering

[lib/widgets/canvas_area.dart](lib/widgets/canvas_area.dart) Stack order:

1. Background (memory image / asset / network URL / gradient fallback),
   optionally wrapped in `ColorFiltered` for brightness/contrast/warmth.
2. **Pexels frame overlay** (Image.network from `PexelsCacheService`
   lookup against `kFrames[selectedFrame].id`) at `frameOpacity`. Renders
   only when the URL has resolved; silently absent until it does.
3. `_CanvasElementWidget` per element (drag + pinch-scale + rotate).

`CanvasArea` is wrapped in a `RepaintBoundary` keyed by `repaintKey` —
this is what gets rendered to PNG. Canvas is square (`size = screen width`).

**Element gesture detail:** `_CanvasElementWidget` adds `_kPad` (28 px) of
transparent padding around content to widen the pinch hit-area, offsets
its `Positioned` by `-_kPad` so visible content stays at `element.position`.
A single `onScaleUpdate` handles pan, pinch-scale (clamped 0.25–5.0), and
rotation together.

### Font rendering in the canvas

All three canvas fonts (Poppins, NotoSans, YatraOne) are **bundled** in
pubspec.yaml — no network resolution. `canvas_area._resolveTextStyle`
returns a `TextStyle` with raw `fontFamily` + `fontFamilyFallback:
['NotoSans']` so Devanagari/Gujarati glyphs on Poppins or YatraOne
automatically fall through to NotoSans. Unknown family names fall back to
NotoSans wholesale (never crash with "No font family by name X").

### Editor state & undo

`_EditorScreenState` holds: elements, selection index, active tab,
background source, frame index + opacity, filter values (brightness,
contrast, warmth). Undo is a snapshot stack of `List<CanvasElement>`
(`_snapshot()` before mutating ops, capped at 20 entries). Note: undo
snapshots **elements only** — not background/frame/filter changes.

`resizeToAvoidBottomInset: true` so the Text panel + TextField lift above
the keyboard.

### Bottom tab panels

The toolbar has 5 tabs (`_activeTab`, where `-1` = closed). Each maps to
a panel widget in [lib/widgets/panels/](lib/widgets/panels/):

- **0 Text** → `TextEditPanel` (edits selected text; shows "Add Text" CTA
  + dialog when nothing selected). Text alignment uses 3 explicit icon
  buttons (left/center/right) that each set the alignment directly, not a
  cycling chip.
- **1 Stickers** → `StickerPanel` (emoji categories from `StickerData`).
- **2 Frames** → `FramePanel` — Pexels-backed `kFrames`, with a shuffle
  icon to re-resolve all URLs.
- **3 Filters** → `FilterPanel`.
- **4 Templates** → `TemplatePanel` — Pexels-backed `kTemplates`.

Panel height is hardcoded per-tab in `_panelHeight`.

### Export, save, share

`_exportAndPreview()` deselects the active element, then in a post-frame
callback calls `RenderRepaintBoundary.toImage(pixelRatio: 3.0)` → PNG
bytes → pushes `PreviewScreen(imageBytes:)`.

[lib/services/save_share_service.dart](lib/services/save_share_service.dart):

- `saveToGallery(bytes)` → writes to the **device Photos gallery** via the
  `gal` package (MediaStore on Android, Photos library on iOS) under album
  "Suprabhat". Returns `SaveStatus.success` / `permissionDenied` / `failed`.
  Permission-denied triggers a dialog with an "Open Settings" button
  (`Gal.open()`).
- `shareImage(bytes)` → writes a private copy to the app documents dir and
  invokes `share_plus`'s share sheet.

## Platform services

[lib/services/](lib/services/) holds the platform-shaped services that are
reused across apps. They're independent of Suprabhat's editor features:

### Crash reporting + analytics — `AppLog`

[analytics_service.dart](lib/services/analytics_service.dart). Facade over
Firebase Core + Crashlytics + Analytics.

- `AppLog.init()` is the **first** thing in `main()`. Boots Firebase and
  routes `FlutterError.onError` + `PlatformDispatcher.instance.onError`
  to Crashlytics. Wrapped in try/catch and platform-gated so a missing
  config never crashes startup.
- `AppLog.event(name, params)` → Analytics `logEvent` **and** a Crashlytics
  breadcrumb, so a crash report shows the trail before it.
- `AppLog.setKey(k, v)` / `AppLog.screen(name)` → Crashlytics custom keys
  (searchable context like current screen / language) + Analytics user
  property / screen_view.
- `AppLog.error(e, stack, reason:)` → non-fatal `recordError`.
- All `debugPrint` calls are wrapped in `if (kDebugMode)` so R8 strips
  them from release builds (zero logcat noise, no string formatting cost).

Instrumented events (incomplete list): `app_opened`, screen views,
`create_greeting_tapped`, `quote_of_day_tapped`, `quote_refresh`,
`quote_copy`, `quote_share_image`, `language_changed`, `background_chosen`,
`pexels_search`, `pexels_shuffle`, `text_added`, `sticker_added`,
`template_applied`, `export_started`, `image_saved` (with `status` enum),
`share_success`, `share_app_link` (with `lang`), `update_available`,
`update_immediate_start`, `update_flexible_start`,
`update_flexible_complete`, `review_rate_tapped`, `review_dismissed`,
`notif_opt_in` (with `granted`), `notif_tap_local`, `notif_tap_fcm`,
`notif_tap_fcm_initial`, `notif_received_foreground`.

### Remote Config — `RemoteConfigService`

[remote_config_service.dart](lib/services/remote_config_service.dart).
Pulls live flags from Firebase Remote Config. Exposes `ValueNotifier`s so
UI rebuilds when ops flip flags in the Firebase console (no restart).

Remote Config keys:

- `maintenance_mode` (bool, default false) — flips `MaintenanceGate` to
  the maintenance screen.
- `maintenance_message` (string) — body text on the maintenance screen.
- `force_update` (bool, default false) — true → immediate (blocking)
  update flow; false → flexible (background download + restart prompt).
- `pexels_api_key` (string, default empty) — overrides the baked-in
  Pexels key. `ApiConfig.pexelsApiKey` prefers this; falls back to the
  `--dart-define`-injected value. Lets ops rotate / kill the key without
  a new APK.
- `template_queries` (JSON string, default `{}`) — `{"t1":"diwali","…"}`
  swaps the Pexels search query per template id. Lets ops re-theme by
  festival from the console without an update.
- `frame_queries` (JSON string, default `{}`) — same shape for
  decorative frame overlays.

`RemoteConfigService.onConfigUpdated` subscribes to live updates (typically
arrives within seconds of a console publish); cache minimum fetch interval
is 1 h. `refresh()` bypasses the cache (used by maintenance screen's
"Try again" button).

### Maintenance screen + gate

[maintenance_screen.dart](lib/screens/maintenance_screen.dart) has both:

- `MaintenanceGate(child: ...)` — a `ValueListenableBuilder` that swaps
  the child for `MaintenanceScreen` when `maintenanceMode` is true. Used
  by `SplashScreen._goHome` to wrap `HomeScreen`.
- `MaintenanceScreen` — friendly full-screen takeover with the logo, the
  localised maintenance message, and a "Try again" button that
  re-fetches Remote Config.

### In-app update — `UpdateService`

[update_service.dart](lib/services/update_service.dart). Wraps Google
Play's in-app update API (Android-only, no-ops on iOS / sideloaded).
Called from `HomeScreen.initState` post-frame.

- `RemoteConfigService.forceUpdate=true` → `InAppUpdate.performImmediateUpdate()`
  (blocking full-screen).
- Otherwise → `startFlexibleUpdate()` + `completeFlexibleUpdate()`
  (background download + restart prompt).
- `_checkedThisSession` gates so it runs once per app session.

### Rate the app — `ReviewService` + feedback dialog

[review_service.dart](lib/services/review_service.dart) +
[widgets/feedback_dialog.dart](lib/widgets/feedback_dialog.dart).

- `ReviewService.recordShare()` called after each successful share
  (preview_screen `_share`). After `_minShares = 3`, `shouldAsk()` returns
  true.
- Home screen post-frame calls `showFeedbackDialogIfReady(context)` ~2 s
  after launch. Dialog → "Rate Now" triggers `InAppReview.requestReview()`
  (falls back to `openStoreListing()`). "Later" dismisses — in both cases
  `_kReviewAsked` is set so we never re-prompt (Google guidance).

### Firebase Cloud Messaging — `MessagingService`

[messaging_service.dart](lib/services/messaging_service.dart).

- Every install subscribes to topic `all_users` on first launch →
  broadcast from Firebase Console → Messaging reaches the fleet without
  per-user token bookkeeping.
- Background handler is a top-level `@pragma('vm:entry-point')` function
  (FCM requirement) — no-op since Android auto-renders the notification.
- Foreground messages re-render via local notifications (Android drops
  foreground FCM by default).
- Tap-to-open: Android's default click action launches MainActivity
  (singleTop). Taps are logged as `notif_tap_fcm` /
  `notif_tap_fcm_initial`.

### Local notifications — `NotificationService`

[notification_service.dart](lib/services/notification_service.dart).
`flutter_local_notifications` + `timezone`.

- `scheduleDailyMorning(hour=7)` → `zonedSchedule(... matchDateTimeComponents:
  time)` with `AndroidScheduleMode.inexactAllowWhileIdle` (no exact-alarm
  permission needed).
- `hasBeenPrompted` / `markPrompted()` — persisted via SharedPreferences
  so the opt-in dialog never re-prompts.
- Small icon: `@drawable/ic_notification` (monochrome vector sunrise;
  Android tints it with `notification_color` = brand orange).
- `show(...)` helper used by `MessagingService` to re-render FCM
  foreground messages.

### Ads — `AdService` + singletons

[ad_service.dart](lib/services/ad_service.dart).

- `AdConfig.bannerId` / `interstitialId` injected via `secrets.json`;
  default to Google's official **test** units when absent (dev never
  serves real ads).
- `AdConfig.testDeviceIds` — hardcoded list of dev / QA device hex IDs.
  **CRITICAL**: a real ad tap from a non-test device = AdMob account
  flagged for invalid traffic. Add every dev device here. Registered via
  `updateRequestConfiguration()` **before** `MobileAds.instance.initialize()`
  so even the first ad is test traffic.
- `BannerAdWidget` — zero-height until loaded; pinned at the bottom of
  home (does not break layout when ad hasn't loaded yet).
- `InterstitialAdService.instance` — frequency-capped singleton (`_everyN=2`
  qualifying actions, `_minInterval=60s`), preloads the next ad after
  each show. `_withAd(action)` on Share, WhatsApp share and
  Save-to-Device buttons on `PreviewScreen`.

### Share the app

[share_app_service.dart](lib/services/share_app_service.dart).
`ShareAppService.shareLink()` — localised message (`tr('share_app_text')`)
+ Play Store URL via `share_plus`. Triggered by the share icon on the
home header.

### Pexels image cache — `PexelsCacheService`

[pexels_cache_service.dart](lib/services/pexels_cache_service.dart).
Resolves and caches a Pexels image URL for any `PexelsResolvable` (both
`TemplateItem` and `FrameItem` implement it).

- SharedPreferences-persisted (`pexels_template_<id>` → `"<ts>|<url>"`),
  7-day TTL.
- `prefetch(items)` on app startup for `kTemplates ∪ kFrames` so
  thumbnails are ready by the time the user scrolls.
- `revision` `ValueNotifier<int>` bumped on every eviction — template
  / frame thumbnail widgets listen and re-resolve so a "Shuffle" tap
  instantly refreshes the strip without manual plumbing.
- `shuffleAll(items)` wipes and re-fetches — used by the shuffle icon
  on the home templates strip and the frame panel.

### Localization — `LocaleService` + `tr()`

[locale_service.dart](lib/services/locale_service.dart).
`LocaleService.locale` (`ValueNotifier<String>`, persisted). `tr('key')`
resolves against `kStrings` in
[app_strings.dart](lib/l10n/app_strings.dart) (key → `{hi, gu, en}`
table), falls back to English, falls back to the key.

`main.dart` wraps `MaterialApp` in a `ValueListenableBuilder` on
`LocaleService.locale`, so changing language rebuilds the whole app.
`localizationsDelegates` use `flutter_localizations`.

Default language: **Hindi**. Home header has a 🌐 language switcher and a
share icon (direct `ShareAppService.shareLink()` — no bottom sheet).

### Quotes — `QuoteService`

[quote_service.dart](lib/services/quote_service.dart). Loads
`assets/data/quotes.json` at startup.

- `todaysQuote(lang)` — deterministic per-calendar-day (all users see the
  same quote on the same date).
- `randomQuote(lang, exclude)` — random from the bundled pool.
- `freshQuote(lang)` — for English, tries
  `https://zenquotes.io/api/random`; falls back to `randomQuote` on any
  failure (offline, rate limit, parse error). Hindi/Gujarati always use
  the bundled pool.

The Quote-of-the-Day card (`_QuoteOfDayCard` in `home_screen.dart`) is
stateful with three icon action buttons: **Refresh** (next random /
fresh), **Copy** (clipboard + snackbar), **Share** (opens editor with
`greetingTemplateFor(currentQuote)` + `autoExport: true` — editor flow,
not raw text share). Tapping the card body opens the same editor flow
using today's deterministic quote.

## Pexels-driven templates + frames

Both are compile-time lists with runtime query overrides from Remote Config:

- [templates_data.dart](lib/utils/templates_data.dart) — `kTemplates` (8
  items). Each `TemplateItem` has `id`, `name`, `defaultQuery`, gradient
  colours (fallback while the Pexels image loads), and a `List<TemplateText>`
  with **fractional** `xFraction` / `yFraction` positions (`_applyTemplate`
  multiplies by canvas size). `TemplateItem.query` is a getter that reads
  `RemoteConfigService.templateQuery(id)` first, then falls back to
  `defaultQuery`.
- [frames_data.dart](lib/utils/frames_data.dart) — `kFrames` (5 items,
  decorative overlays: Floral / Bokeh / Sparkle / Vintage / Festive).
  Same `query` getter pattern with `RemoteConfigService.frameQuery(id)`.

Thumbnail widgets (home `_TemplateCard`, editor `_TemplateTile`, frame
`_PexelsThumb`) are all stateful, listen to `PexelsCacheService.revision`,
and re-resolve on bump. Load-state UX: gradient placeholder while
resolving, dark scrim behind text for legibility when the photo lands,
graceful fallback to the gradient if the URL 404s.

### Daily greeting composition

[templates_data.dart](lib/utils/templates_data.dart):

- `dailyTemplate()` — rotates through `kTemplates` by calendar day.
- `greetingTemplateFor(Quote q)` — builds a `TemplateItem` carrying `q` as
  its main text on today's base template's Pexels image + colours.
  Auto-picks a readable text colour from the background's luminance.
- `todaysGreetingTemplate()` — thin wrapper using today's deterministic
  quote. Used by the quote card body tap.

## Secrets, signing, release pipeline

### secrets.json (git-ignored)

Injected at build time via `--dart-define-from-file=secrets.json`. Holds
`PEXELS_API_KEY`, `ADMOB_BANNER_ANDROID`, `ADMOB_INTERSTITIAL_ANDROID`.
Template: `secrets.example.json`. Pexels key can also be overridden at
runtime via Remote Config `pexels_api_key`.

### Release signing

- `android/key.properties` (git-ignored) — holds `storeFile`,
  `storePassword`, `keyAlias`, `keyPassword`.
- Keystore: `~/suprabhat-upload.jks` on the Mac (outside the project,
  `chmod 600`); `storeFile` in `key.properties` holds its absolute path.
  The original on the Windows PC is the spare — losing every copy means
  the app can never be updated on Play.
- Upload-key SHA1 (check after any release build with
  `keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab | grep -E "Owner|SHA1"`):
  `F6:38:F6:F4:CF:CA:DA:60:3C:5D:C2:CE:62:A1:5B:77:CE:50:83:5F`.
- `android/app/build.gradle.kts` reads `key.properties` if present and
  signs release with it; falls back to the debug keystore otherwise
  (so `flutter run --release` still works for dev).
- Template at `android/key.properties.template` with the `keytool`
  command baked into the comments.

### R8 / ProGuard

`android/app/build.gradle.kts` enables `isMinifyEnabled = true` and
`isShrinkResources = true` on release.
[android/app/proguard-rules.pro](android/app/proguard-rules.pro) holds
keep rules for Flutter engine, Firebase, AdMob, Play Core
(in_app_update / in_app_review), local notifications, share_plus,
image_picker, path_provider, permission_handler, Kotlin coroutines +
metadata. `SourceFile` / `LineNumberTable` preserved for Crashlytics.

### Obfuscation

Release scripts pass `--obfuscate --split-debug-info=symbols`. The
`symbols/` folder is git-ignored but **keep it private** — you need it
to de-obfuscate Crashlytics traces. Archive a copy per release before a
new release build overwrites it. The v1.0.1+2 symbols are archived
read-only in `symbols_v1.0.1+2_backup/` (git-ignored via `app.*.symbols`).
For a check-only build, send `--split-debug-info` to a scratch folder
instead of `symbols/`.

## Permissions (Play Store policy-compliant)

`android/app/src/main/AndroidManifest.xml`:

- `READ_EXTERNAL_STORAGE` with `android:maxSdkVersion="32"` — only
  requested on Android 12 and below. image_picker uses MediaStore on
  those versions.
- `WRITE_EXTERNAL_STORAGE` with `android:maxSdkVersion="28"` — only
  needed on Android 9 and below. `gal` uses MediaStore on 10+.
- `POST_NOTIFICATIONS` — Android 13+ runtime grant for notifications.
- **Deliberately NO `READ_MEDIA_IMAGES`** — Google Play's Photos & Video
  Permissions policy forbids it for one-shot image pickers.
  `image_picker` on Android 13+ automatically uses the system **Photo
  Picker** when this permission is absent, which is policy-compliant.
- **Deliberately NO `CAMERA`** — image_picker uses the system camera
  intent (`ACTION_IMAGE_CAPTURE`) which the OS handles. Declaring
  `CAMERA` would force a runtime prompt the user doesn't expect.
- `uses-feature android:hardware.camera android:required="false"` so
  non-camera tablets aren't filtered out.
- AdMob `APPLICATION_ID` meta-data (public, not a secret).
- FCM defaults (`default_notification_icon`, `default_notification_color`,
  `default_notification_channel_id`).

## Firebase setup

- Project: `suprabhat-321a4`.
- `android/app/google-services.json` is **present and git-ignored** (our
  conservative default — Firebase officially says it's safe to commit).
- `com.google.gms.google-services` + `com.google.firebase.crashlytics`
  gradle plugins declared in `android/settings.gradle.kts`, applied in
  `android/app/build.gradle.kts`.
- `Firebase.initializeApp()` works without a `firebase_options.dart` on
  Android (reads `google-services.json` resources).
- iOS not yet configured.

## Localization

Lightweight, no codegen. **Default language: Hindi.**

- [lib/l10n/app_strings.dart](lib/l10n/app_strings.dart) — `kStrings`:
  `key → {hi, gu, en}` translation table.
- Adding a string: add to `kStrings` for all three languages, then use
  `tr('key')` in the widget. Keep brand "Suprabhat" and emojis
  untranslated.
- Daily quote is language-aware: `QuoteService.todaysQuote(lang:)` filters
  `quotes.json`.

## Text rendering note

Canvas text blocks are given an explicit width (`canvasSize * 0.8`, clamped
120–320) in `_CanvasElementWidget._buildContent` so left/center/right
alignment is visible even on a single line. `_applyTemplate` pins template
text to `TextAlign.left` to keep authored positions
(`xFraction` = left edge). Editor panels (text/filter/frame) are wrapped
in `SingleChildScrollView` to avoid bottom overflow at large text scales.

## Fonts

All bundled in pubspec.yaml (no network needed):

- **NotoSans** (Regular + Bold) — multilingual fallback. Devanagari /
  Gujarati / Unicode support offline.
- **Poppins** (Regular + Bold) — UI chrome default.
- **YatraOne** (Regular) — festive Devanagari display font (user-pickable
  for greeting text).

UI theme in `main.dart` sets `fontFamily: 'Poppins'` with
`fontFamilyFallback: ['NotoSans']`. Canvas text uses the user-selected
family with the same NotoSans fallback.

## Theme

AppColors in [lib/utils/constants.dart](lib/utils/constants.dart):

- Primary `#FF7A00` (orange)
- Secondary `#FFD54F` (yellow)
- Background `#FFF8E1` (cream)
- Text `#212121`

Wired into Material 3 `ThemeData` in `main.dart`. App is **portrait-locked**.
Editor screen uses a dark (`grey[900]`) chrome, distinct from the cream
app theme.

## Assets

Declared in `pubspec.yaml`:

- `assets/app_logo.png` — logo used on splash + home header.
- `assets/data/quotes.json` — bundled Hindi / Gujarati / English quotes.
- `assets/fonts/` — NotoSans + Poppins + YatraOne TTFs.

Backgrounds and frames are **not bundled** — they're fetched from Pexels
and cached.

## Dependencies of note

Core: `firebase_core`, `firebase_crashlytics`, `firebase_analytics`,
`firebase_remote_config`, `firebase_messaging`,
`google_mobile_ads`, `in_app_update`, `in_app_review`,
`flutter_local_notifications`, `timezone`, `shared_preferences`,
`http` (Pexels + ZenQuotes), `gal` (save to gallery), `share_plus`,
`url_launcher`, `package_info_plus`, `image_picker`, `permission_handler`,
`flutter_colorpicker`.

**Not used**: `google_fonts` — all fonts are bundled.

## Environment (Mac)

The project lives at `~/Documents/GitHub/suprabhat_app`, outside any
cloud sync (never put it inside iCloud or OneDrive — sync locks `build/`
files and breaks Gradle). The Windows copy is behind: don't build or
commit there any more.

| Tool | Mac (branch `toolchain-upgrade`) | Last release v1.0.1+2 (Windows, `main`) |
|---|---|---|
| Flutter / Dart | 3.50.1 / 3.14.0 (FVM global default) | 3.41.7 / 3.11.5 |
| JDK | Android Studio's bundled JBR 25 | — |
| Gradle wrapper | 9.5.0 | 8.14 |
| AGP / Kotlin | 9.3.1 / 2.4.20 | 8.11.1 / 2.2.20 |
| Java target | 17 (`kotlin { compilerOptions }`) | 17 (`kotlinOptions`) |

- **`toolchain-upgrade` is not merged into `main` yet.** `main` builds
  only with Gradle 8.x (needs Java 17/21), so on this Mac build from
  `toolchain-upgrade`. Merge only after a release build from it passes a
  real-phone test via Play internal testing (ads, notifications,
  share/save, gallery picker, Crashlytics).
- Use the Mac's newest tools; upgrade the project to fit them, never
  reinstall older versions.
- Expected noise on Flutter 3.50: `analyze` shows ~26
  `deprecated_member_use` infos (`package:flutter/material.dart` →
  `material_ui`) — migration is a later task; a build warning that some
  plugins still apply the separate Kotlin Gradle Plugin (fixes itself as
  plugins update); and an "unobfuscated DWARF debugging information"
  warning on release builds — compare AAB size with v1.0.1+2 before the
  next release.

## Release status

- v1.0.1+2 uploaded to Play Store, currently **in review**.
- READ_MEDIA_IMAGES policy rejection resolved by removing the permission
  (uses Photo Picker on Android 13+).
- Privacy policy at `privacy-policy.html` in the repo root — host this
  at a stable URL and link it from Play Console + AdMob.
