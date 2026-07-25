import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'analytics_service.dart';
import 'api_service.dart';

/// Anything that resolves to a Pexels-hosted image — a template background,
/// a decorative frame overlay, etc. Implementations supply a stable [id]
/// (used as the cache key) and a [query] (the Pexels search term).
abstract class PexelsResolvable {
  String get id;
  String get query;
}

/// Resolves and caches a Pexels image URL for each resolvable item so
/// strips can render thumbnails instantly on later app opens and the
/// editor can apply a remote background / frame the moment the user picks
/// one.
///
/// Cache layout (SharedPreferences):
///   pexels_template_<id>  →  "<millisSinceEpoch>|<url>"
/// Entries older than [_ttl] are treated as expired so users see fresh
/// pictures occasionally without us hammering the Pexels API every launch.
class PexelsCacheService {
  static const _prefix = 'pexels_template_';
  static const _ttl = Duration(days: 7);
  static final _rng = Random();

  static SharedPreferences? _prefs;
  static final Map<String, String> _mem = {};

  /// Bumped every time entries are evicted or refreshed. Thumbnail widgets
  /// listen to this so a Shuffle tap rebuilds them and they re-resolve
  /// against the (now empty) cache, picking up fresh images.
  static final ValueNotifier<int> revision = ValueNotifier(0);

  /// Load any non-expired cached URLs into memory. Safe to call repeatedly.
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final key in _prefs!.getKeys()) {
      if (!key.startsWith(_prefix)) continue;
      final raw = _prefs!.getString(key);
      if (raw == null) continue;
      final sep = raw.indexOf('|');
      if (sep <= 0) continue;
      final ts = int.tryParse(raw.substring(0, sep)) ?? 0;
      if (now - ts > _ttl.inMilliseconds) {
        await _prefs!.remove(key);
        continue;
      }
      _mem[key.substring(_prefix.length)] = raw.substring(sep + 1);
    }
  }

  /// Returns the cached URL for [id] or null if not cached yet.
  static String? cached(String id) => _mem[id];

  /// Resolve a Pexels image URL for [item]. Returns the cached value
  /// when available, otherwise hits the API and caches the result. Returns
  /// null on any failure — callers should fall back to a placeholder.
  static Future<String?> resolve(PexelsResolvable item) async {
    final hit = _mem[item.id];
    if (hit != null) return hit;
    if (!ApiService.isConfigured) return null;
    try {
      final images = await ApiService.searchImages(item.query);
      if (images.isEmpty) return null;
      final picked = images[_rng.nextInt(images.length)].originalUrl;
      _mem[item.id] = picked;
      await _prefs?.setString(
        '$_prefix${item.id}',
        '${DateTime.now().millisecondsSinceEpoch}|$picked',
      );
      return picked;
    } catch (e, s) {
      AppLog.error(e, s, reason: 'pexels resolve failed for ${item.id}');
      return null;
    }
  }

  /// Force a fresh fetch for [item], replacing the cached entry.
  static Future<String?> refresh(PexelsResolvable item) async {
    _mem.remove(item.id);
    await _prefs?.remove('$_prefix${item.id}');
    revision.value++;
    return resolve(item);
  }

  /// Wipe the cache for [items] and re-fetch all in parallel. Widgets that
  /// listen to [revision] (template / frame thumbs) rebuild and pick up the
  /// new URLs. Used by the home "Shuffle" button and the frame panel's
  /// shuffle icon.
  static Future<void> shuffleAll(Iterable<PexelsResolvable> items) async {
    AppLog.event('pexels_shuffle', params: {'count': items.length});
    for (final i in items) {
      _mem.remove(i.id);
      await _prefs?.remove('$_prefix${i.id}');
    }
    // First bump: widgets clear their thumbnails (so the user sees the
    // shuffle happened immediately, not after the network round-trip).
    revision.value++;
    await Future.wait(items.map(resolve));
    // Second bump: thumbnails read the freshly-resolved URLs.
    revision.value++;
  }

  /// Fire-and-forget pre-fetch of every supplied item — call this on app
  /// startup so strips already have thumbnails by the time the user scrolls
  /// to them. Awaits all in parallel.
  static Future<void> prefetch(Iterable<PexelsResolvable> items) async {
    await init();
    await Future.wait(
      items.where((t) => !_mem.containsKey(t.id)).map(resolve),
    );
  }
}
