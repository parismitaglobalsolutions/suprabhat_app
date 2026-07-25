import 'package:share_plus/share_plus.dart';
import 'analytics_service.dart';
import 'locale_service.dart';

/// Lets the user share a friendly invite + Play Store link to a friend.
/// The message is localized via `tr()` so a Hindi user sends Hindi, a
/// Gujarati user sends Gujarati, and an English user sends English.
class ShareAppService {
  static const _packageName = 'com.parismitaglobalsolutions.suprabhat_app';
  static const _playStoreUrl =
      'https://play.google.com/store/apps/details?id=$_packageName';

  static Future<void> shareLink() async {
    AppLog.event('share_app_link', params: {'lang': LocaleService.locale.value});
    await Share.share(
      '${tr('share_app_text')}\n\n$_playStoreUrl',
      subject: tr('share_app_subject'),
    );
  }
}
