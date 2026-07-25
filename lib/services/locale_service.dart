import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';

/// Lightweight app localization (no codegen). The whole app rebuilds when
/// [locale] changes because `main` wraps MaterialApp in a ValueListenableBuilder.
///
/// Default language is **Hindi** (the core audience). Choice is persisted.
class LocaleService {
  static const supported = ['hi', 'gu', 'en'];
  static const _kLang = 'app_lang';

  /// Current language code: 'hi' | 'gu' | 'en'. Listenable.
  static final ValueNotifier<String> locale = ValueNotifier<String>('hi');

  static SharedPreferences? _prefs;

  static Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final saved = _prefs?.getString(_kLang);
    locale.value = (saved != null && supported.contains(saved)) ? saved : 'hi';
  }

  static Future<void> setLocale(String code) async {
    if (!supported.contains(code)) return;
    locale.value = code;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kLang, code);
  }

  static Locale get materialLocale => Locale(locale.value);

  /// Human label for a language code (shown in the switcher).
  static String labelFor(String code) {
    switch (code) {
      case 'hi':
        return 'हिन्दी';
      case 'gu':
        return 'ગુજરાતી';
      default:
        return 'English';
    }
  }
}

/// Translate a key for the current locale. Falls back to English, then the key.
String tr(String key) {
  final lang = LocaleService.locale.value;
  final entry = kStrings[key];
  if (entry == null) return key;
  return entry[lang] ?? entry['en'] ?? key;
}
