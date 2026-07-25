import 'package:flutter/material.dart';
import '../services/pexels_cache_service.dart';
import '../services/quote_service.dart';
import '../services/locale_service.dart';
import '../services/remote_config_service.dart';

class TemplateItem implements PexelsResolvable {
  @override
  final String id;
  final String name;
  final Color color1;
  final Color color2;
  final AlignmentGeometry gradientBegin;
  final AlignmentGeometry gradientEnd;
  final List<TemplateText> texts;
  /// The compile-time default Pexels search query. Use [query] to read the
  /// effective value (which may be overridden by Remote Config).
  final String defaultQuery;

  const TemplateItem({
    required this.id,
    required this.name,
    required String query,
    required this.color1,
    required this.color2,
    this.gradientBegin = Alignment.topLeft,
    this.gradientEnd = Alignment.bottomRight,
    required this.texts,
  }) : defaultQuery = query;

  /// Effective Pexels query — RC override if present, else the compile-time
  /// default. Lets ops re-theme the strip from the Firebase console without
  /// shipping a new APK (e.g. swap to "Diwali" queries during the festival).
  @override
  String get query =>
      RemoteConfigService.templateQuery(id) ?? defaultQuery;
}

class TemplateText {
  final String content;
  final double xFraction; // 0.0–1.0 of canvas width
  final double yFraction; // 0.0–1.0 of canvas height
  final double fontSize;
  final Color color;
  final String fontFamily;
  final FontWeight fontWeight;
  final bool hasShadow;
  final Color bgColor;

  const TemplateText({
    required this.content,
    required this.xFraction,
    required this.yFraction,
    this.fontSize = 28,
    this.color = Colors.white,
    this.fontFamily = 'Poppins',
    this.fontWeight = FontWeight.bold,
    this.hasShadow = true,
    this.bgColor = Colors.transparent,
  });
}

const List<TemplateItem> kTemplates = [
  TemplateItem(
    id: 't1',
    name: 'Sunrise',
    query: 'sunrise mountains',
    color1: Color(0xFFFF7A00),
    color2: Color(0xFFFFD54F),
    texts: [
      TemplateText(
          content: '🌅 सुप्रभात',
          xFraction: 0.08,
          yFraction: 0.28,
          fontSize: 32,
          fontFamily: 'NotoSans'),
      TemplateText(
          content: 'Good Morning!',
          xFraction: 0.10,
          yFraction: 0.50,
          fontSize: 22),
      TemplateText(
          content: 'Have a beautiful day ✨',
          xFraction: 0.05,
          yFraction: 0.65,
          fontSize: 16),
    ],
  ),
  TemplateItem(
    id: 't2',
    name: 'Rose Pink',
    query: 'pink roses flowers morning',
    color1: Color(0xFFE91E63),
    color2: Color(0xFFFF80AB),
    texts: [
      TemplateText(
          content: '🌹 शुभ प्रभात',
          xFraction: 0.10,
          yFraction: 0.25,
          fontSize: 30,
          fontFamily: 'NotoSans'),
      TemplateText(
          content: 'A new day, a new blessing',
          xFraction: 0.06,
          yFraction: 0.50,
          fontSize: 18),
    ],
  ),
  TemplateItem(
    id: 't3',
    name: 'Ocean Blue',
    query: 'ocean sea sunrise',
    color1: Color(0xFF1565C0),
    color2: Color(0xFF42A5F5),
    gradientBegin: Alignment.topCenter,
    gradientEnd: Alignment.bottomCenter,
    texts: [
      TemplateText(
          content: '🌊 Good Morning',
          xFraction: 0.10,
          yFraction: 0.30,
          fontSize: 28),
      TemplateText(
          content: 'May peace guide your day',
          xFraction: 0.08,
          yFraction: 0.50,
          fontSize: 17),
    ],
  ),
  TemplateItem(
    id: 't4',
    name: 'Forest Green',
    query: 'forest morning green leaves',
    color1: Color(0xFF1B5E20),
    color2: Color(0xFF66BB6A),
    texts: [
      TemplateText(
          content: '🌿 Namaste 🙏',
          xFraction: 0.12,
          yFraction: 0.25,
          fontSize: 30),
      TemplateText(
          content: 'सुप्रभात',
          xFraction: 0.20,
          yFraction: 0.48,
          fontSize: 28,
          fontFamily: 'NotoSans'),
      TemplateText(
          content: 'May today bring you joy!',
          xFraction: 0.06,
          yFraction: 0.65,
          fontSize: 16),
    ],
  ),
  TemplateItem(
    id: 't5',
    name: 'Golden',
    query: 'golden sunrise field',
    color1: Color(0xFFFF8F00),
    color2: Color(0xFFFFECB3),
    gradientBegin: Alignment.topCenter,
    gradientEnd: Alignment.bottomCenter,
    texts: [
      TemplateText(
        content: '✨ Subh Prabhat ✨',
        xFraction: 0.05,
        yFraction: 0.35,
        fontSize: 26,
        color: Color(0xFF5D4037),
        hasShadow: false,
      ),
      TemplateText(
        content: 'आज का दिन शुभ हो',
        xFraction: 0.08,
        yFraction: 0.55,
        fontSize: 20,
        color: Color(0xFF4E342E),
        fontFamily: 'NotoSans',
        hasShadow: false,
      ),
    ],
  ),
  TemplateItem(
    id: 't6',
    name: 'Purple',
    query: 'lavender flowers morning',
    color1: Color(0xFF4A148C),
    color2: Color(0xFFCE93D8),
    texts: [
      TemplateText(
          content: '💜 Good Morning',
          xFraction: 0.10,
          yFraction: 0.30,
          fontSize: 28),
      TemplateText(
          content: 'शुभ प्रभात 🌸',
          xFraction: 0.12,
          yFraction: 0.50,
          fontSize: 24,
          fontFamily: 'NotoSans'),
    ],
  ),
  TemplateItem(
    id: 't7',
    name: 'Warm White',
    query: 'white flowers blossom morning',
    color1: Color(0xFFFFF8E1),
    color2: Color(0xFFFFE0B2),
    texts: [
      TemplateText(
        content: '🌺 Good Morning',
        xFraction: 0.08,
        yFraction: 0.28,
        fontSize: 28,
        color: Color(0xFFBF360C),
        hasShadow: false,
      ),
      TemplateText(
        content: 'Wishing you sunshine\nand smiles today!',
        xFraction: 0.05,
        yFraction: 0.48,
        fontSize: 16,
        color: Color(0xFF5D4037),
        hasShadow: false,
      ),
    ],
  ),
  TemplateItem(
    id: 't8',
    name: 'Devotional',
    query: 'temple devotion lamps sunrise',
    color1: Color(0xFFFF6F00),
    color2: Color(0xFFFDD835),
    texts: [
      TemplateText(
          content: '🕉️ ॐ नमः शिवाय',
          xFraction: 0.08,
          yFraction: 0.22,
          fontSize: 26,
          fontFamily: 'NotoSans'),
      TemplateText(
          content: 'शुभ प्रभात 🙏',
          xFraction: 0.12,
          yFraction: 0.45,
          fontSize: 28,
          fontFamily: 'NotoSans'),
      TemplateText(
          content: 'May God bless you always',
          xFraction: 0.05,
          yFraction: 0.65,
          fontSize: 15),
    ],
  ),
];

/// A stable day number used to rotate daily content deterministically.
int _dayNumber([DateTime? now]) =>
    (now ?? DateTime.now()).difference(DateTime(2020)).inDays;

/// Today's featured template (rotates daily through [kTemplates]).
TemplateItem dailyTemplate([DateTime? now]) =>
    kTemplates[_dayNumber(now) % kTemplates.length];

/// A ready-to-share greeting built from today's quote on today's colours.
/// Shared by the Quote-of-the-Day card and the one-tap "Today's Greeting".
TemplateItem todaysGreetingTemplate([DateTime? now]) =>
    greetingTemplateFor(
      QuoteService.todaysQuote(now: now, lang: LocaleService.locale.value),
      now: now,
    );

/// Build a greeting template carrying [q] as its main text. Used by the
/// Quote-of-the-Day card's "Share" button so the user lands in the editor
/// with the *current* quote (the one they tapped Refresh for), not the
/// frozen calendar-day quote.
TemplateItem greetingTemplateFor(Quote q, {DateTime? now}) {
  final base = dailyTemplate(now);
  final font = q.lang == 'en' ? 'Poppins' : 'NotoSans';

  // Pick readable text colour from the background's luminance.
  final avgLuminance =
      (base.color1.computeLuminance() + base.color2.computeLuminance()) / 2;
  final isLightBg = avgLuminance > 0.6;
  final textColor = isLightBg ? const Color(0xFF3E2723) : Colors.white;

  return TemplateItem(
    id: 'today_${_dayNumber(now)}_${q.text.hashCode}',
    name: 'Today',
    // Reuse the daily base's Pexels query so the cache can hit on first paint.
    query: base.query,
    color1: base.color1,
    color2: base.color2,
    gradientBegin: base.gradientBegin,
    gradientEnd: base.gradientEnd,
    texts: [
      TemplateText(
        content: '🌅 सुप्रभात • Good Morning',
        xFraction: 0.08,
        yFraction: 0.16,
        fontSize: 20,
        color: textColor,
        fontFamily: 'NotoSans',
        hasShadow: !isLightBg,
      ),
      TemplateText(
        content: q.text,
        xFraction: 0.08,
        yFraction: 0.40,
        fontSize: 22,
        color: textColor,
        fontFamily: font,
        hasShadow: !isLightBg,
      ),
    ],
  );
}
