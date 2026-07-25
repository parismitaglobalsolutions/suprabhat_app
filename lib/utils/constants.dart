import 'package:flutter/material.dart';
import '../services/remote_config_service.dart';

class AppColors {
  static const Color primary = Color(0xFFFF7A00);
  static const Color secondary = Color(0xFFFFD54F);
  static const Color background = Color(0xFFFFF8E1);
  static const Color textDark = Color(0xFF212121);
  static const Color cardBg = Color(0xFFFFF3E0);
  static const Color surface = Colors.white;
  static const Color divider = Color(0xFFE0E0E0);
}

class AppFonts {
  // All fonts are bundled in pubspec.yaml (no network needed) so the canvas
  // always renders the user's choice, even offline. Keep this list in sync
  // with the fonts: section of pubspec.yaml.
  static const List<Map<String, String>> options = [
    {'name': 'Poppins', 'label': 'Poppins (English)'},
    {'name': 'NotoSans', 'label': 'Noto Sans (हिन्दी / ગુજ)'},
    {'name': 'YatraOne', 'label': 'Yatra One (उत्सव)'},
  ];
}

class ApiConfig {
  /// Pexels API key, resolved at runtime.
  ///
  /// Lookup order:
  ///   1. Firebase Remote Config `pexels_api_key` (if non-empty). Lets you
  ///      rotate or kill the key from the Firebase console without shipping
  ///      a new APK.
  ///   2. `--dart-define-from-file=secrets.json` bake-time value.
  ///
  /// Security note: neither approach hides the key from an attacker who
  /// reverse-engineers a released APK. The protection that matters is on
  /// Pexels' side (rate limiting + key revocation). RC just makes rotation
  /// fast when abuse is detected.
  static const String _bakedKey =
      String.fromEnvironment('PEXELS_API_KEY', defaultValue: '');

  static String get pexelsApiKey {
    final remote = RemoteConfigService.pexelsKey.value;
    return remote.isNotEmpty ? remote : _bakedKey;
  }
}

class StickerData {
  static const Map<String, List<String>> categories = {
    'Flowers': ['🌸', '🌺', '🌼', '🌻', '🌹', '🌷', '💐', '🪷', '🌿', '🍃'],
    'Sun & Sky': ['☀️', '🌅', '🌄', '🌈', '⭐', '✨', '🌙', '💫', '🌤️', '⛅'],
    'Religious': ['🙏', '🕉️', '☮️', '🪔', '📿', '🔱', '🛕', '🪬', '🔔', '🎐'],
    'Nature': ['🦋', '🐦', '🌱', '🍀', '🌾', '🪴', '🌊', '🏔️', '🌳', '🍁'],
    'Love': ['❤️', '🧡', '💛', '💚', '💙', '💜', '🤍', '💝', '💖', '💗'],
    'Happy': ['😊', '🥰', '😇', '🌞', '🎊', '🎉', '🥳', '😄', '🤗', '😍'],
  };
}

const List<Color> kPresetColors = [
  Colors.white,
  Colors.black,
  Color(0xFFFF7A00),
  Color(0xFFFFD54F),
  Color(0xFFE91E63),
  Color(0xFF9C27B0),
  Color(0xFF3F51B5),
  Color(0xFF2196F3),
  Color(0xFF00BCD4),
  Color(0xFF4CAF50),
  Color(0xFFFF5722),
  Color(0xFF795548),
];
