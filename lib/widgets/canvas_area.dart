import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/canvas_element.dart';
import '../models/text_element.dart';
import '../models/sticker_element.dart';
import '../services/pexels_cache_service.dart';
import '../utils/filter_utils.dart';
import '../utils/frames_data.dart';

class CanvasArea extends StatelessWidget {
  final GlobalKey repaintKey;
  final double size;

  // Background source (only one is used at a time)
  final Uint8List? bgMemory;
  final String? bgAsset;
  final String? bgNetworkUrl;
  final Color bgColor1;
  final Color bgColor2;

  // Frame overlay
  final int? selectedFrame;
  final double frameOpacity;

  // Filters
  final double brightness;
  final double contrast;
  final double warmth;

  // Canvas elements (text / stickers)
  final List<CanvasElement> elements;
  final int? selectedIndex;

  // Interaction callbacks
  final VoidCallback onBackgroundTap;
  final Function(int index) onElementTap;
  final Function(int index, Offset newPos, double newScale, double newRotation)
      onElementUpdate;
  final Function(int index) onElementDoubleTap;

  const CanvasArea({
    super.key,
    required this.repaintKey,
    required this.size,
    this.bgMemory,
    this.bgAsset,
    this.bgNetworkUrl,
    this.bgColor1 = const Color(0xFFFF7A00),
    this.bgColor2 = const Color(0xFFFFD54F),
    this.selectedFrame,
    this.frameOpacity = 1.0,
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.warmth = 0.0,
    required this.elements,
    this.selectedIndex,
    required this.onBackgroundTap,
    required this.onElementTap,
    required this.onElementUpdate,
    required this.onElementDoubleTap,
  });

  Widget _buildBackground() {
    if (bgMemory != null) {
      return Image.memory(bgMemory!,
          width: size, height: size, fit: BoxFit.cover);
    }
    if (bgAsset != null) {
      return Image.asset(bgAsset!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildGradient());
    }
    if (bgNetworkUrl != null) {
      return Image.network(bgNetworkUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : _buildGradient(),
          errorBuilder: (_, __, ___) => _buildGradient());
    }
    return _buildGradient();
  }

  Widget _buildGradient() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgColor1, bgColor2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  bool get _hasFilter => !FilterUtils.isDefault(
      brightness: brightness, contrast: contrast, warmth: warmth);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintKey,
      child: SizedBox(
        width: size,
        height: size,
        child: ClipRect(
          child: GestureDetector(
            onTap: onBackgroundTap,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Background with optional colour filter
                if (_hasFilter)
                  ColorFiltered(
                    colorFilter: FilterUtils.combined(
                      brightness: brightness,
                      contrast: contrast,
                      warmth: warmth,
                    ),
                    child: _buildBackground(),
                  )
                else
                  _buildBackground(),

                // Frame overlay (Pexels-fetched, on top of background and
                // below elements). Skips rendering entirely if Pexels hasn't
                // resolved a URL yet — the user just sees no frame until it
                // arrives, which is fine for a decorative overlay.
                if (selectedFrame != null &&
                    selectedFrame! < kFrames.length &&
                    PexelsCacheService.cached(kFrames[selectedFrame!].id) !=
                        null)
                  Opacity(
                    opacity: frameOpacity,
                    child: Image.network(
                      PexelsCacheService.cached(kFrames[selectedFrame!].id)!,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),

                // Canvas elements
                for (int i = 0; i < elements.length; i++)
                  _CanvasElementWidget(
                    element: elements[i],
                    canvasSize: size,
                    isSelected: selectedIndex == i,
                    onTap: () => onElementTap(i),
                    onDoubleTap: () => onElementDoubleTap(i),
                    onUpdate: (pos, scale, rot) =>
                        onElementUpdate(i, pos, scale, rot),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Internal draggable/scalable element widget
// ---------------------------------------------------------------------------

class _CanvasElementWidget extends StatefulWidget {
  final CanvasElement element;
  final double canvasSize;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final Function(Offset position, double scale, double rotation) onUpdate;

  const _CanvasElementWidget({
    required this.element,
    required this.canvasSize,
    required this.isSelected,
    required this.onTap,
    required this.onDoubleTap,
    required this.onUpdate,
  });

  @override
  State<_CanvasElementWidget> createState() => _CanvasElementWidgetState();
}

// Extra transparent padding so two-finger pinch registers outside visible bounds.
const double _kPad = 28.0;

class _CanvasElementWidgetState extends State<_CanvasElementWidget> {
  late Offset _startPos;
  late double _startScale;
  late double _startRotation;
  late Offset _startFocal;

  void _onScaleStart(ScaleStartDetails d) {
    _startPos = widget.element.position;
    _startScale = widget.element.scale;
    _startRotation = widget.element.rotation;
    _startFocal = d.focalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    final delta = d.focalPoint - _startFocal;
    // Position tracks the element origin (top-left of visual content, not of
    // the padded hit-area widget).
    final newPos = _startPos + delta;
    final newScale = (_startScale * d.scale).clamp(0.25, 5.0);
    final newRot = _startRotation + d.rotation;
    widget.onUpdate(newPos, newScale, newRot);
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    // Offset Positioned by -_kPad so the visible content stays exactly at
    // el.position, while the transparent padding extends the touch area outward.
    return Positioned(
      left: el.position.dx - _kPad,
      top: el.position.dy - _kPad,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        child: Transform.rotate(
          angle: el.rotation,
          alignment: Alignment.center,
          child: Transform.scale(
            scale: el.scale,
            alignment: Alignment.center,
            child: Padding(
              // Transparent padding = extended hit area; visually invisible.
              padding: const EdgeInsets.all(_kPad),
              child: Container(
                decoration: widget.isSelected
                    ? BoxDecoration(
                        border: Border.all(color: Colors.white70, width: 1.5),
                        borderRadius: BorderRadius.circular(4),
                      )
                    : null,
                padding: const EdgeInsets.all(4),
                child: _buildContent(el),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(CanvasElement el) {
    if (el is TextElement) {
      // Give the text block a real width so left/center/right alignment is
      // visible (otherwise the box shrinks to the text and alignment is a no-op,
      // even for a single line).
      final textWidth = (widget.canvasSize * 0.8).clamp(120.0, 320.0);
      return SizedBox(
        width: textWidth,
        child: Container(
          decoration: el.bgColor != Colors.transparent
              ? BoxDecoration(
                  color: el.bgColor.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          padding: el.bgColor != Colors.transparent
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : EdgeInsets.zero,
          child: Text(
            el.text,
            textAlign: el.textAlign,
            // All AppFonts options are bundled in pubspec, so raw fontFamily
            // resolves correctly without any network/google_fonts lookup.
            style: _resolveTextStyle(el),
          ),
        ),
      );
    }
    if (el is StickerElement) {
      return Text(el.emoji, style: TextStyle(fontSize: el.baseSize));
    }
    return const SizedBox.shrink();
  }

  /// Build the TextStyle for a [TextElement]. Every font in [AppFonts.options]
  /// is bundled in pubspec.yaml, so raw fontFamily Just Works — no network
  /// lookup, no surprise runtime errors. Unknown families fall back to
  /// NotoSans (bundled multilingual) so the canvas never goes blank.
  TextStyle _resolveTextStyle(TextElement el) {
    final shadows = el.hasShadow
        ? [
            Shadow(
              color: Colors.black.withValues(alpha: 0.55),
              offset: const Offset(1.5, 1.5),
              blurRadius: 4,
            ),
          ]
        : null;
    const bundled = {'NotoSans', 'Poppins', 'YatraOne'};
    final family = bundled.contains(el.fontFamily) ? el.fontFamily : 'NotoSans';
    return TextStyle(
      fontFamily: family,
      // Devanagari/Gujarati glyphs only exist in NotoSans — fall back to it
      // automatically when the chosen font lacks a glyph (e.g. Hindi text on
      // Poppins shows as boxes otherwise).
      fontFamilyFallback: const ['NotoSans'],
      fontSize: el.fontSize,
      color: el.color,
      fontWeight: el.fontWeight,
      fontStyle: el.isItalic ? FontStyle.italic : FontStyle.normal,
      shadows: shadows,
    );
  }
}
