import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'utils/constants.dart';
import 'services/ad_service.dart';
import 'services/quote_service.dart';
import 'services/notification_service.dart';
import 'services/messaging_service.dart';
import 'services/locale_service.dart';
import 'services/analytics_service.dart';
import 'services/remote_config_service.dart';
import 'services/pexels_cache_service.dart';
import 'utils/templates_data.dart';
import 'utils/frames_data.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Crash reporting first, so errors during the rest of startup are captured.
  await AppLog.init();
  AppLog.event('app_opened');
  // Load the offline quote pack + saved language before first frame.
  await QuoteService.load();
  await LocaleService.load();
  AppLog.setKey('language', LocaleService.locale.value);
  // Pull live config (maintenance flag, force-update flag, messages). Wrapped
  // safely inside the service — defaults stay in place if Firebase is down.
  await RemoteConfigService.init();
  // Warm the Pexels cache so template thumbnails and frame overlays already
  // have URLs by the time the user reaches the home strip / editor.
  // Failures (offline, no API key) just leave placeholders in place.
  PexelsCacheService.prefetch([...kTemplates, ...kFrames]);
  // Schedule the daily reminder (delivery starts once the user grants
  // permission via the gentle prompt on the home screen).
  NotificationService.init()
      .then((_) => NotificationService.scheduleDailyMorning());
  // Initialise Firebase Cloud Messaging so broadcasts from the Firebase
  // console reach every install via the "all_users" topic. Fire-and-forget
  // — failures (emulator without Play services, etc.) are caught internally.
  MessagingService.init();
  // Fire-and-forget: ad init must never block or crash app startup.
  AdService.init().then((_) => InterstitialAdService.instance.preload());
  runApp(const SuprabhatApp());
}

class SuprabhatApp extends StatelessWidget {
  const SuprabhatApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole app when the language changes.
    return ValueListenableBuilder<String>(
      valueListenable: LocaleService.locale,
      builder: (context, lang, _) => MaterialApp(
        title: 'Suprabhat',
        debugShowCheckedModeBanner: false,
        locale: LocaleService.materialLocale,
        supportedLocales:
            LocaleService.supported.map((c) => Locale(c)).toList(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            secondary: AppColors.secondary,
          ),
          scaffoldBackgroundColor: AppColors.background,
          // Bundled Poppins for UI chrome; NotoSans falls in for Hindi /
          // Gujarati glyphs (Poppins doesn't ship those). All bundled — no
          // network needed, no google_fonts runtime surprises.
          fontFamily: 'Poppins',
          fontFamilyFallback: const ['NotoSans'],
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textDark,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              fontFamily: 'Poppins',
              fontFamilyFallback: ['NotoSans'],
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          chipTheme: const ChipThemeData(
            selectedColor: AppColors.primary,
            labelStyle: TextStyle(fontSize: 12),
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
