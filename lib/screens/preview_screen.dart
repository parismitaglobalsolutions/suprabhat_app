import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/save_share_service.dart';
import '../services/ad_service.dart';
import '../services/locale_service.dart';
import '../services/analytics_service.dart';
import '../services/review_service.dart';
import '../utils/constants.dart';

class PreviewScreen extends StatefulWidget {
  final Uint8List imageBytes;

  const PreviewScreen({super.key, required this.imageBytes});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    AppLog.screen('preview');
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final status = await SaveShareService.saveToGallery(widget.imageBytes);
    if (!mounted) return;
    AppLog.event('image_saved', params: {'status': status.name});
    setState(() {
      _saving = false;
      _saved = status == SaveStatus.success;
    });

    switch (status) {
      case SaveStatus.success:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('saved_ok')),
          backgroundColor: Colors.green,
        ));
      case SaveStatus.permissionDenied:
        // OS denied photo access. Offer to open settings so the user can
        // grant it without hunting through the system UI.
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr('save_permission_title')),
            content: Text(tr('save_permission_body')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(tr('not_now')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  SaveShareService.openGallerySettings();
                },
                child: Text(tr('open_settings')),
              ),
            ],
          ),
        );
      case SaveStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('save_fail')),
          backgroundColor: Colors.red,
        ));
    }
  }

  // Show a (frequency-capped) interstitial, then run the action regardless of
  // whether an ad appeared. Older users never get stuck behind a failed ad.
  void _withAd(VoidCallback action) {
    AppLog.event('share_tapped');
    InterstitialAdService.instance.maybeShow(onDone: action);
  }

  Future<void> _share() async {
    final ok = await SaveShareService.shareImage(widget.imageBytes);
    if (ok) {
      AppLog.event('share_success');
      // Bump the rate-us counter — the gentle prompt appears once the user
      // has shared a few greetings (handled on the home screen).
      await ReviewService.recordShare();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('share_fail')),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(tr('preview'), style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ── Image preview ──────────────────────────────────────────────
          Expanded(
            child: Center(
              child: InteractiveViewer(
                child: Image.memory(
                  widget.imageBytes,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // ── Action buttons ─────────────────────────────────────────────
          // SafeArea(top:false) keeps the action buttons above the gesture
          // navigation bar / home indicator on phones that have one.
          SafeArea(
            top: false,
            child: Container(
              color: Colors.grey[900],
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
              children: [
                // Share (primary)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _withAd(_share),
                    icon: const Icon(Icons.share, size: 22),
                    label: Text(tr('share'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // WhatsApp shortcut
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _withAd(_share),
                    icon: const Text('📱', style: TextStyle(fontSize: 20)),
                    label: Text(tr('share_whatsapp'),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w500)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Save to device — wrapped in the frequency-capped
                // interstitial so a save counts as a monetizable action too.
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : () => _withAd(_save),
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(_saved ? Icons.check : Icons.download, size: 20),
                    label: Text(
                      _saving
                          ? tr('saving')
                          : _saved
                              ? tr('saved')
                              : tr('save_device'),
                      style: const TextStyle(fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}
