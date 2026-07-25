import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/templates_data.dart';
import '../services/ad_service.dart';
import '../services/quote_service.dart';
import '../services/notification_service.dart';
import '../services/locale_service.dart';
import '../services/analytics_service.dart';
import '../services/update_service.dart';
import '../services/share_app_service.dart';
import '../services/pexels_cache_service.dart';
import '../widgets/feedback_dialog.dart';
import 'image_source_screen.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    AppLog.screen('home');
    // After first frame, gently offer the daily morning reminder (once),
    // check Play Store for a newer version (in-app update), and — if the
    // user has shared enough — ask for a rating. Each helper is independently
    // gated and silently no-ops if not appropriate.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _maybeAskNotify();
      // Don't block on the others — they have their own gating + error
      // handling and shouldn't slow the home screen's first interaction.
      UpdateService.checkAndPrompt();
      if (mounted) {
        // Slight delay so the rating dialog doesn't fight other prompts.
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) await showFeedbackDialogIfReady(context);
      }
    });
  }

  Future<void> _maybeAskNotify() async {
    if (await NotificationService.hasBeenPrompted) return;
    await NotificationService.markPrompted();
    if (!mounted) return;
    final wants = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('notif_title')),
        content: Text(
          tr('notif_body'),
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('not_now')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('yes_remind')),
          ),
        ],
      ),
    );
    if (wants == true) {
      // Trigger the OS prompt (Android 13+ / iOS). If the user denies,
      // skip scheduling — the OS would silently drop the reminders anyway,
      // and rescheduling on every app open just burns battery.
      final granted = await NotificationService.requestPermission();
      if (granted) {
        await NotificationService.scheduleDailyMorning();
      }
      AppLog.event('notif_opt_in', params: {'granted': granted});
    } else {
      AppLog.event('notif_declined');
    }
  }

  /// Language picker (Hindi / Gujarati / English).
  Future<void> _pickLanguage() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('choose_language')),
        children: LocaleService.supported.map((code) {
          final selected = LocaleService.locale.value == code;
          return SimpleDialogOption(
            onPressed: () {
              LocaleService.setLocale(code);
              AppLog.event('language_changed', params: {'lang': code});
              AppLog.setKey('language', code);
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected ? AppColors.primary : Colors.grey,
                    size: 20),
                const SizedBox(width: 12),
                Text(LocaleService.labelFor(code),
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Push a route and refresh state on return (so any home-screen UI that
  /// depends on shared prefs / streak-like counters stays current).
  Future<void> _go(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // ── Hero header ──────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.vertical(bottom: Radius.circular(32)),
                      ),
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.10),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(6),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    'assets/app_logo.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Text('🌅',
                                          style: TextStyle(fontSize: 28)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text('Suprabhat',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                                            fontSize: 26,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                    Text(tr('tagline'),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                                            fontSize: 13,
                                            color: Colors.white70)),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: _pickLanguage,
                                tooltip: tr('choose_language'),
                                icon: const Icon(Icons.language,
                                    color: Colors.white),
                              ),
                              IconButton(
                                onPressed: ShareAppService.shareLink,
                                tooltip: tr('share_app'),
                                icon: const Icon(Icons.share,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),

                          // Create Greeting button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                AppLog.event('create_greeting_tapped');
                                _go(const ImageSourceScreen());
                              },
                              icon: const Icon(Icons.add_photo_alternate,
                                  size: 22),
                              label: Text(tr('create_greeting'),
                                  style: const TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                elevation: 0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Browse Templates button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _go(const EditorScreen(initialTab: 4)),
                              icon:
                                  const Icon(Icons.grid_view_rounded, size: 20),
                              label: Text(tr('browse_templates'),
                                  style: const TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                    color: Colors.white70, width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Quote of the Day ─────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _QuoteOfDayCard(
                        onReturn: () => mounted ? setState(() {}) : null),
                  ),

                  // ── Templates strip ──────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tr('templates'),
                              style: const TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                                  fontSize: 18, fontWeight: FontWeight.w600)),
                          Row(
                            children: [
                              // Shuffle the whole strip — clears the Pexels
                              // cache for kTemplates and re-fetches so the
                              // user gets brand-new photos on tap.
                              IconButton(
                                onPressed: () => PexelsCacheService
                                    .shuffleAll(kTemplates),
                                tooltip: tr('shuffle'),
                                icon: const Icon(Icons.shuffle, size: 20),
                                color: AppColors.primary,
                              ),
                              TextButton(
                                onPressed: () =>
                                    _go(const EditorScreen(initialTab: 4)),
                                child: Text(tr('see_all')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: kTemplates.length,
                        itemBuilder: (_, i) =>
                            _TemplateCard(template: kTemplates[i]),
                      ),
                    ),
                  ),

                  // ── How to use ───────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
                      child: Text(tr('how_to_use'),
                          style: const TextStyle(fontFamily: 'Poppins', fontFamilyFallback: <String>['NotoSans'],
                              fontSize: 18, fontWeight: FontWeight.w600)),
                    ),
                  ),

                  SliverList(
                    delegate: SliverChildListDelegate([
                      _TipTile(
                        step: '1',
                        icon: Icons.image_outlined,
                        title: tr('tip1_title'),
                        subtitle: tr('tip1_sub'),
                      ),
                      _TipTile(
                        step: '2',
                        icon: Icons.text_fields,
                        title: tr('tip2_title'),
                        subtitle: tr('tip2_sub'),
                      ),
                      _TipTile(
                        step: '3',
                        icon: Icons.share,
                        title: tr('tip3_title'),
                        subtitle: tr('tip3_sub'),
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ],
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}

/// "Quote of the Day" card with refresh / copy / share buttons.
///
/// Starts on the deterministic-per-day quote so all users see the same one
/// on first open. Tapping refresh swaps to a random quote (zenquotes.io for
/// English, bundled pack for hi/gu). Tapping the card body still opens the
/// editor prefilled with today's greeting.
class _QuoteOfDayCard extends StatefulWidget {
  final VoidCallback onReturn;
  const _QuoteOfDayCard({required this.onReturn});

  @override
  State<_QuoteOfDayCard> createState() => _QuoteOfDayCardState();
}

class _QuoteOfDayCardState extends State<_QuoteOfDayCard> {
  late Quote _quote;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _quote = QuoteService.todaysQuote(lang: LocaleService.locale.value);
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    AppLog.event('quote_refresh');
    final next = await QuoteService.freshQuote(
      lang: LocaleService.locale.value,
      exclude: _quote.text,
    );
    if (!mounted) return;
    setState(() {
      _quote = next;
      _refreshing = false;
    });
  }

  Future<void> _copy() async {
    AppLog.event('quote_copy');
    await Clipboard.setData(ClipboardData(text: _quote.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr('quote_copied')),
      duration: const Duration(seconds: 2),
      backgroundColor: AppColors.primary,
    ));
  }

  /// Open the editor pre-filled with the current quote so the user can tweak
  /// the greeting and share the image. Mirrors the body-tap behaviour but
  /// uses the *current* (possibly refreshed) quote rather than today's.
  Future<void> _share() async {
    AppLog.event('quote_share_image');
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          initialTemplate: greetingTemplateFor(_quote),
          autoExport: true,
        ),
      ),
    );
    widget.onReturn();
  }

  Future<void> _useInEditor() async {
    AppLog.event('quote_of_day_tapped');
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          initialTemplate: todaysGreetingTemplate(),
          autoExport: true,
        ),
      ),
    );
    widget.onReturn();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Material(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _useInEditor,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🌅', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text(tr('quote_of_day'),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontFamilyFallback: ['NotoSans'],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        _quote.text,
                        key: ValueKey(_quote.text),
                        style: const TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 17,
                            height: 1.4,
                            color: AppColors.textDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Action row — big tap targets so older users hit them easily.
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: Row(
                children: [
                  _QuoteActionBtn(
                    icon: _refreshing
                        ? Icons.hourglass_top_rounded
                        : Icons.refresh_rounded,
                    label: tr('refresh'),
                    onTap: _refreshing ? null : _refresh,
                  ),
                  _QuoteActionBtn(
                    icon: Icons.copy_rounded,
                    label: tr('copy'),
                    onTap: _copy,
                  ),
                  _QuoteActionBtn(
                    icon: Icons.share_rounded,
                    label: tr('share'),
                    onTap: _share,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wide Material-style action button used inside the quote card. Each button
/// fills 1/3 of the row so they're easy to tap with imprecise fingers.
class _QuoteActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _QuoteActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final color = disabled ? Colors.grey : AppColors.primary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stateful card so we can swap the placeholder gradient for the actual
/// Pexels thumbnail as soon as it resolves from cache / network.
class _TemplateCard extends StatefulWidget {
  final TemplateItem template;
  const _TemplateCard({required this.template});

  @override
  State<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<_TemplateCard> {
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    PexelsCacheService.revision.addListener(_syncFromCache);
    _syncFromCache();
  }

  @override
  void dispose() {
    PexelsCacheService.revision.removeListener(_syncFromCache);
    super.dispose();
  }

  /// Reads the latest cached URL, kicks off a resolve if the cache was
  /// cleared (e.g. after Shuffle). Always safe to call.
  void _syncFromCache() {
    if (!mounted) return;
    final cached = PexelsCacheService.cached(widget.template.id);
    setState(() => _imageUrl = cached);
    if (cached == null) {
      PexelsCacheService.resolve(widget.template).then((url) {
        if (mounted && url != null) setState(() => _imageUrl = url);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview =
        widget.template.texts.isNotEmpty ? widget.template.texts.first : null;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                EditorScreen(initialTemplate: widget.template)),
      ),
      child: Container(
        width: 95,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: _imageUrl == null
              ? LinearGradient(
                  colors: [
                    widget.template.color1,
                    widget.template.color2,
                  ],
                  begin: widget.template.gradientBegin,
                  end: widget.template.gradientEnd,
                )
              : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_imageUrl != null)
              Image.network(
                _imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        widget.template.color1,
                        widget.template.color2,
                      ],
                    ),
                  ),
                ),
              ),
            // Dark scrim so light text stays readable on any photo.
            if (_imageUrl != null)
              Container(color: Colors.black.withValues(alpha: 0.18)),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (preview != null)
                    Text(
                      // Slice by codepoints — substring() can split surrogate
                      // pairs (e.g. emoji) and produce malformed UTF-16.
                      preview.content.runes.length > 14
                          ? '${String.fromCharCodes(preview.content.runes.take(14))}…'
                          : preview.content,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: preview.fontFamily,
                        fontSize: 9,
                        color: preview.color,
                        fontWeight: preview.fontWeight,
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 2)
                        ],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    widget.template.name,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 2)
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  final String step;
  final IconData icon;
  final String title;
  final String subtitle;

  const _TipTile({
    required this.step,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(step,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Icon(icon, color: AppColors.primary.withValues(alpha: 0.6), size: 22),
        ],
      ),
    );
  }
}
