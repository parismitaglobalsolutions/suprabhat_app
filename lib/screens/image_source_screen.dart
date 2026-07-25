import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/image_service.dart';
import '../services/api_service.dart';
import '../models/api_image.dart';
import '../utils/constants.dart';
import '../services/locale_service.dart';
import '../services/analytics_service.dart';
import 'editor_screen.dart';

class ImageSourceScreen extends StatefulWidget {
  const ImageSourceScreen({super.key});

  @override
  State<ImageSourceScreen> createState() => _ImageSourceScreenState();
}

class _ImageSourceScreenState extends State<ImageSourceScreen> {
  final _searchCtrl = TextEditingController();
  List<ApiImage> _results = [];
  bool _searching = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    AppLog.screen('image_source');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickGallery() async {
    final bytes = await ImageService.pickFromGallery();
    if (bytes != null && mounted) {
      AppLog.event('background_chosen', params: {'source': 'gallery'});
      _openEditor(bgMemory: bytes);
    }
  }

  Future<void> _pickCamera() async {
    final bytes = await ImageService.captureFromCamera();
    if (bytes != null && mounted) {
      AppLog.event('background_chosen', params: {'source': 'camera'});
      _openEditor(bgMemory: bytes);
    }
  }

  void _pickNetworkImage(ApiImage img) {
    AppLog.event('background_chosen', params: {'source': 'pexels'});
    _openEditor(bgNetworkUrl: img.originalUrl);
  }

  void _openEditor(
      {Uint8List? bgMemory, String? bgAsset, String? bgNetworkUrl}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          initialBgMemory: bgMemory,
          initialBgAsset: bgAsset,
          initialBgNetworkUrl: bgNetworkUrl,
        ),
      ),
    );
  }

  Future<void> _search() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _searching = true;
      _searchError = null;
      _results = [];
    });
    AppLog.event('pexels_search', params: {'query': q});
    try {
      final imgs = await ApiService.searchImages(q);
      setState(() => _results = imgs);
      AppLog.event('pexels_search_result', params: {'count': imgs.length});
    } catch (e, s) {
      setState(() => _searchError = e.toString());
      AppLog.error(e, s, reason: 'pexels_search failed for "$q"');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _loadMorning() async {
    setState(() {
      _searching = true;
      _searchError = null;
      _results = [];
    });
    AppLog.event('pexels_load_morning');
    try {
      final imgs = await ApiService.getMorningImages();
      setState(() => _results = imgs);
    } catch (e, s) {
      setState(() => _searchError = e.toString());
      AppLog.error(e, s, reason: 'pexels load_morning failed');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr('choose_background')),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      // SafeArea(top:false) — AppBar already handles top inset; this keeps
      // scrollable content above the gesture-nav / home indicator.
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Camera & Gallery ────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _SourceButton(
                  icon: Icons.camera_alt_outlined,
                  label: tr('camera'),
                  color: const Color(0xFF1565C0),
                  onTap: _pickCamera,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SourceButton(
                  icon: Icons.photo_library_outlined,
                  label: tr('gallery'),
                  color: const Color(0xFF6A1B9A),
                  onTap: _pickGallery,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Online search ───────────────────────────────────────────────
          _SectionHeader(title: tr('search_online')),
          const SizedBox(height: 10),

          if (!ApiService.isConfigured)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Text(
                tr('key_missing'),
                style: const TextStyle(fontSize: 13, color: Color(0xFF7B6000)),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: tr('search_hint'),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  child: const Icon(Icons.search, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _loadMorning,
              icon: const Text('🌅'),
              label: Text(tr('load_morning')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],

          const SizedBox(height: 12),

          if (_searching)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator()))
          else if (_searchError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_searchError!,
                  style: const TextStyle(color: Colors.red, fontSize: 13)),
            )
          else if (_results.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _results.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (_, i) {
                final img = _results[i];
                return GestureDetector(
                  onTap: () => _pickNetworkImage(img),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(img.smallUrl, fit: BoxFit.cover),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            color: Colors.black45,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Text(
                              img.photographer,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 8),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 24),
        ],
      ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark),
      );
}
