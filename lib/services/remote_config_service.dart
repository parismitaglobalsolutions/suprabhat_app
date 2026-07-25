import 'dart:async';
import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'analytics_service.dart';

/// Live config from Firebase Remote Config.
///
/// Flags are exposed as `ValueListenable`s so widgets (e.g. the maintenance
/// gate) can rebuild automatically when a remote change lands without us
/// having to restart the app.
///
/// Remote keys (configure these in the Firebase console):
///   - maintenance_mode   (bool)    — true → show full-screen takeover
///   - maintenance_message (string) — body text on the maintenance screen
///   - force_update       (bool)    — true → IMMEDIATE update (blocks UI)
///   - pexels_api_key     (string)  — override for the bundled Pexels key.
///                                    Lets you rotate / kill the key without
///                                    shipping a new APK.
///   - template_queries   (JSON)    — `{"t1":"diwali lights", ...}` swaps
///                                    the Pexels search query per template
///                                    so you can theme by festival from the
///                                    Firebase console.
///   - frame_queries      (JSON)    — same shape for decorative frame
///                                    overlays.
class RemoteConfigService {
  static final ValueNotifier<bool> maintenanceMode = ValueNotifier(false);
  static final ValueNotifier<String> maintenanceMessage =
      ValueNotifier('We are upgrading the app. Please check back shortly.');
  static final ValueNotifier<bool> forceUpdate = ValueNotifier(false);
  static final ValueNotifier<String> pexelsKey = ValueNotifier('');

  static Map<String, String> _templateQueries = const {};
  static Map<String, String> _frameQueries = const {};

  /// RC-supplied override for a template's Pexels query, or null if there
  /// is no override (caller should fall back to the compile-time default).
  static String? templateQuery(String id) => _templateQueries[id];

  /// Same as [templateQuery] but for frame overlays.
  static String? frameQuery(String id) => _frameQueries[id];

  static FirebaseRemoteConfig? _rc;

  /// Initialise Remote Config. Safe to call once at startup. Wrapped in a
  /// try/catch so a missing/misconfigured Firebase project never crashes the
  /// app — defaults stay in place and the user sees a normal home screen.
  static Future<void> init() async {
    try {
      _rc = FirebaseRemoteConfig.instance;
      await _rc!.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        // 1h cache is the sweet spot for ops-style flags (faster than the
        // 12h default but still cheap on quota).
        minimumFetchInterval: const Duration(hours: 1),
      ));
      await _rc!.setDefaults(<String, dynamic>{
        'maintenance_mode': false,
        'maintenance_message': maintenanceMessage.value,
        'force_update': false,
        'pexels_api_key': '',
        'template_queries': '{}',
        'frame_queries': '{}',
      });
      await _rc!.fetchAndActivate();
      _readAll();

      // Realtime updates while the app is running — flip a flag from the
      // Firebase console and the running app reflects it within seconds.
      _rc!.onConfigUpdated.listen((_) async {
        try {
          await _rc!.activate();
          _readAll();
        } catch (e, s) {
          AppLog.error(e, s, reason: 'remote_config activate failed');
        }
      });
    } catch (e, s) {
      // Don't propagate — defaults already in place.
      AppLog.error(e, s, reason: 'remote_config init failed');
    }
  }

  static void _readAll() {
    if (_rc == null) return;
    maintenanceMode.value = _rc!.getBool('maintenance_mode');
    final msg = _rc!.getString('maintenance_message');
    if (msg.isNotEmpty) maintenanceMessage.value = msg;
    forceUpdate.value = _rc!.getBool('force_update');
    pexelsKey.value = _rc!.getString('pexels_api_key');
    _templateQueries = _decodeMap(_rc!.getString('template_queries'));
    _frameQueries = _decodeMap(_rc!.getString('frame_queries'));
  }

  /// Decode a JSON object like `{"t1":"diwali","t2":"holi"}` into a Map.
  /// Tolerates empty / malformed input — returns {} so callers always have
  /// a usable map.
  static Map<String, String> _decodeMap(String raw) {
    if (raw.isEmpty) return const {};
    try {
      final decoded = json.decode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (e, s) {
      AppLog.error(e, s, reason: 'remote_config bad json: $raw');
    }
    return const {};
  }

  /// Force a fresh fetch (e.g. when the user taps "Try again" on the
  /// maintenance screen). Bypasses the 1h cache.
  static Future<void> refresh() async {
    if (_rc == null) return;
    try {
      await _rc!.fetch();
      await _rc!.activate();
      _readAll();
    } catch (_) {/* ignore */}
  }
}
