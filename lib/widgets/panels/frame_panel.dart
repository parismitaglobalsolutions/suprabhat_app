import 'package:flutter/material.dart';
import '../../services/locale_service.dart';
import '../../services/pexels_cache_service.dart';
import '../../utils/constants.dart';
import '../../utils/frames_data.dart';

class FramePanel extends StatelessWidget {
  final int? selectedFrame;
  final double opacity;
  final Function(int? frame) onFrameSelected;
  final Function(double opacity) onOpacityChanged;

  const FramePanel({
    super.key,
    required this.selectedFrame,
    required this.opacity,
    required this.onFrameSelected,
    required this.onOpacityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Frame thumbnails + a shuffle icon to swap in fresh Pexels images.
          SizedBox(
            height: 96,
            child: Row(
              children: [
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    children: [
                      _FrameThumb(
                        label: tr('none'),
                        isSelected: selectedFrame == null,
                        onTap: () => onFrameSelected(null),
                        child: Icon(Icons.hide_image_outlined,
                            size: 28, color: Colors.grey.shade400),
                      ),
                      ...List.generate(kFrames.length, (i) {
                        return _FrameThumb(
                          label: kFrames[i].name,
                          isSelected: selectedFrame == i,
                          onTap: () => onFrameSelected(i),
                          child: _PexelsThumb(frame: kFrames[i]),
                        );
                      }),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => PexelsCacheService.shuffleAll(kFrames),
                  tooltip: tr('shuffle'),
                  icon: const Icon(Icons.shuffle, size: 20),
                  color: AppColors.primary,
                ),
              ],
            ),
          ),

          // Opacity slider (only when a frame is active)
          if (selectedFrame != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  const Icon(Icons.opacity, size: 18, color: Colors.grey),
                  Expanded(
                    child: Slider(
                      value: opacity,
                      min: 0.1,
                      max: 1.0,
                      divisions: 9,
                      label: '${(opacity * 100).toInt()}%',
                      onChanged: onOpacityChanged,
                      activeColor: AppColors.primary,
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text('${(opacity * 100).toInt()}%',
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 56×56 thumbnail that resolves a Pexels URL for the given frame.
/// Shows a tiny spinner while loading and a plain grey square if Pexels
/// is unreachable — keeps the strip from breaking.
class _PexelsThumb extends StatefulWidget {
  final FrameItem frame;
  const _PexelsThumb({required this.frame});

  @override
  State<_PexelsThumb> createState() => _PexelsThumbState();
}

class _PexelsThumbState extends State<_PexelsThumb> {
  String? _url;
  bool _failed = false;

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

  void _syncFromCache() {
    if (!mounted) return;
    final cached = PexelsCacheService.cached(widget.frame.id);
    setState(() {
      _url = cached;
      _failed = false;
    });
    if (cached == null) {
      PexelsCacheService.resolve(widget.frame).then((u) {
        if (!mounted) return;
        setState(() {
          _url = u;
          _failed = u == null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Container(
        color: Colors.grey.shade100,
        child: Icon(Icons.image_not_supported_outlined,
            size: 20, color: Colors.grey.shade400),
      );
    }
    if (_url == null) {
      return Container(
        color: Colors.grey.shade100,
        alignment: Alignment.center,
        child: const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return Image.network(_url!, fit: BoxFit.cover, errorBuilder: (_, __, ___) {
      return Container(
        color: Colors.grey.shade100,
        child: Icon(Icons.image_not_supported_outlined,
            size: 20, color: Colors.grey.shade400),
      );
    });
  }
}

class _FrameThumb extends StatelessWidget {
  final Widget child;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FrameThumb({
    required this.child,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                  width: isSelected ? 2.5 : 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
            const SizedBox(height: 3),
            // Lock text scaling on this tiny indicator label so accessibility
            // text-scale settings don't overflow the fixed-height strip.
            Text(label,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? AppColors.primary : Colors.grey)),
          ],
        ),
      ),
    );
  }
}
