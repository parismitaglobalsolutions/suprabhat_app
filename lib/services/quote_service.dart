import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'analytics_service.dart';

/// A good-morning quote.
class Quote {
  final String text;
  final String lang; // 'hi' | 'gu' | 'en'
  const Quote(this.text, this.lang);
}

/// Loads quotes from the bundled offline pack and exposes random / online
/// helpers so the Quote-of-the-Day card can refresh with new content.
///
/// Hindi & Gujarati always come from the bundled pack (no good free API).
/// English can additionally pull from zenquotes.io for fresh content; if the
/// network fails we silently fall back to a random local quote.
class QuoteService {
  static List<Quote> _quotes = const [];
  static bool _loaded = false;
  static final _rng = Random();

  static Future<void> load() async {
    if (_loaded) return;
    final raw = await rootBundle.loadString('assets/data/quotes.json');
    final list = json.decode(raw) as List<dynamic>;
    _quotes = list
        .map((e) => Quote(
              (e as Map<String, dynamic>)['text'] as String,
              e['lang'] as String? ?? 'en',
            ))
        .toList();
    _loaded = true;
  }

  static bool get isLoaded => _loaded && _quotes.isNotEmpty;

  /// Filter the bundled pack by language (falls back to all if nothing matches).
  static List<Quote> _poolFor(String? lang) {
    if (lang == null) return _quotes;
    final pool = _quotes.where((q) => q.lang == lang).toList();
    return pool.isEmpty ? _quotes : pool;
  }

  /// Deterministic per calendar day — same quote for every user on a given
  /// date. Used for the initial render of the home card.
  static Quote todaysQuote({DateTime? now, String? lang}) {
    if (_quotes.isEmpty) return const Quote('Good Morning!', 'en');
    final list = _poolFor(lang);
    final date = now ?? DateTime.now();
    final dayNumber = date.difference(DateTime(2020)).inDays;
    return list[dayNumber % list.length];
  }

  /// A random quote from the bundled pack — used by the Refresh button so
  /// the card shows fresh content multiple times a day.
  /// [exclude] avoids returning the same text the user is already seeing.
  static Quote randomQuote({String? lang, String? exclude}) {
    if (_quotes.isEmpty) return const Quote('Good Morning!', 'en');
    final list = _poolFor(lang);
    if (list.length == 1) return list.first;
    Quote q;
    var tries = 0;
    do {
      q = list[_rng.nextInt(list.length)];
      tries++;
    } while (exclude != null && q.text == exclude && tries < 6);
    return q;
  }

  /// For English, try to fetch a fresh inspirational quote from the public
  /// zenquotes.io API. Falls back to a random local quote on any failure
  /// (offline, rate limit, parse error) so the UI never gets stuck.
  /// Hindi / Gujarati always use the bundled pack.
  static Future<Quote> freshQuote({String? lang, String? exclude}) async {
    if (lang != 'en') return randomQuote(lang: lang, exclude: exclude);
    try {
      final res = await http
          .get(Uri.parse('https://zenquotes.io/api/random'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List<dynamic>;
        if (data.isNotEmpty) {
          final item = data.first as Map<String, dynamic>;
          final text = (item['q'] as String?)?.trim();
          if (text != null && text.isNotEmpty) {
            AppLog.event('quote_online_ok');
            return Quote(text, 'en');
          }
        }
      }
    } catch (e, s) {
      // Common: offline / rate-limited. Not actionable, just fall back.
      AppLog.error(e, s, reason: 'zenquotes fetch failed');
    }
    return randomQuote(lang: lang, exclude: exclude);
  }
}
