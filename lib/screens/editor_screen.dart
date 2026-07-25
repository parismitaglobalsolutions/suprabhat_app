import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../models/canvas_element.dart';
import '../models/text_element.dart';
import '../models/sticker_element.dart';
import '../services/image_service.dart';
import '../services/locale_service.dart';
import '../services/analytics_service.dart';
import '../utils/constants.dart';
import '../utils/templates_data.dart';
import '../widgets/canvas_area.dart';
import '../services/pexels_cache_service.dart';
import '../widgets/panels/text_panel.dart';
import '../widgets/panels/sticker_panel.dart';
import '../widgets/panels/frame_panel.dart';
import '../widgets/panels/filter_panel.dart';
import '../widgets/panels/template_panel.dart';
import 'preview_screen.dart';

class EditorScreen extends StatefulWidget {
  final Uint8List? initialBgMemory;
  final String? initialBgAsset;
  final String? initialBgNetworkUrl;
  final Color initialBgColor1;
  final Color initialBgColor2;
  final TemplateItem? initialTemplate;
  final int initialTab;

  /// When true (used by the one-tap "Today's Greeting"), the editor renders the
  /// initial template and jumps straight to the share preview — no editing step.
  /// The user can still tap Back to land in the editor and tweak it.
  final bool autoExport;

  const EditorScreen({
    super.key,
    this.initialBgMemory,
    this.initialBgAsset,
    this.initialBgNetworkUrl,
    this.initialBgColor1 = AppColors.primary,
    this.initialBgColor2 = AppColors.secondary,
    this.initialTemplate,
    this.initialTab = -1,
    this.autoExport = false,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _canvasKey = GlobalKey();

  // Canvas elements
  List<CanvasElement> _elements = [];
  int? _selectedIndex;

  // UI state
  int _activeTab = -1;

  // Background
  Uint8List? _bgMemory;
  String? _bgAsset;
  String? _bgNetworkUrl;
  late Color _bgColor1;
  late Color _bgColor2;

  // Frame
  int? _selectedFrame;
  double _frameOpacity = 1.0;

  // Filters
  double _brightness = 0.0;
  double _contrast = 1.0;
  double _warmth = 0.0;

  // Undo stack (snapshots of _elements only)
  final List<List<CanvasElement>> _undoStack = [];

  @override
  void initState() {
    super.initState();
    AppLog.screen('editor');
    _bgMemory = widget.initialBgMemory;
    _bgAsset = widget.initialBgAsset;
    _bgNetworkUrl = widget.initialBgNetworkUrl;
    _bgColor1 = widget.initialBgColor1;
    _bgColor2 = widget.initialBgColor2;
    _activeTab = widget.initialTab;

    if (widget.initialTemplate != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _applyTemplate(widget.initialTemplate!);
        // One-tap flow: once the template is laid out, export straight to share.
        if (widget.autoExport) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _exportAndPreview());
        }
      });
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  double get _canvasSize => MediaQuery.of(context).size.width;

  bool get _canUndo => _undoStack.isNotEmpty;

  void _snapshot() {
    _undoStack.add(List.from(_elements));
    if (_undoStack.length > 20) _undoStack.removeAt(0);
  }

  void _undo() {
    if (!_canUndo) return;
    setState(() {
      _elements = _undoStack.removeLast();
      _selectedIndex = null;
    });
  }

  // ── Element ops ────────────────────────────────────────────────────────────

  void _selectElement(int i) => setState(() {
        _selectedIndex = i;
        if (_elements[i] is TextElement && _activeTab != 0) _activeTab = 0;
      });

  void _deselect() => setState(() => _selectedIndex = null);

  void _updateTransform(int i, Offset pos, double scale, double rot) =>
      setState(() {
        _elements[i] = _elements[i]
            .withTransform(position: pos, scale: scale, rotation: rot);
      });

  void _updateText(TextElement updated) {
    if (_selectedIndex == null) return;
    setState(() => _elements[_selectedIndex!] = updated);
  }

  void _deleteSelected() {
    if (_selectedIndex == null) return;
    _snapshot();
    setState(() {
      _elements.removeAt(_selectedIndex!);
      _selectedIndex = null;
    });
  }

  void _addText(TextElement el) {
    AppLog.event('text_added');
    _snapshot();
    setState(() {
      _elements.add(el);
      _selectedIndex = _elements.length - 1;
      _activeTab = 0;
    });
  }

  void _addSticker(String emoji) {
    AppLog.event('sticker_added', params: {'emoji': emoji});
    _snapshot();
    final c = _canvasSize / 2;
    setState(() {
      _elements.add(StickerElement(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        position: Offset(c - 24, c - 24),
        emoji: emoji,
        baseSize: 48,
      ));
      _selectedIndex = _elements.length - 1;
    });
  }

  void _applyTemplate(TemplateItem t) {
    AppLog.event('template_applied', params: {'template': t.id});
    _snapshot();
    final sz = _canvasSize;
    final cachedUrl = PexelsCacheService.cached(t.id);
    setState(() {
      _bgMemory = null;
      _bgAsset = null;
      // Use the cached Pexels image if we have one; the gradient (color1/2)
      // stays as a behind-the-image fallback while it loads or if the URL
      // 404s. If nothing is cached yet, kick off an async fetch.
      _bgNetworkUrl = cachedUrl;
      _bgColor1 = t.color1;
      _bgColor2 = t.color2;
      // Type the map output so the resulting list is List<CanvasElement>,
      // not List<TextElement> — otherwise later _elements.add(StickerElement)
      // crashes with a runtime cast error.
      _elements = t.texts
          .map<CanvasElement>((tt) => TextElement(
                id: '${t.id}_${tt.xFraction}_${tt.yFraction}',
                position: Offset(tt.xFraction * sz, tt.yFraction * sz),
                text: tt.content,
                fontSize: tt.fontSize,
                color: tt.color,
                fontFamily: tt.fontFamily,
                fontWeight: tt.fontWeight,
                // Left-anchored so the wider text box keeps templates positioned
                // exactly where authored (xFraction = left edge).
                textAlign: TextAlign.left,
                hasShadow: tt.hasShadow,
                bgColor: tt.bgColor,
              ))
          .toList();
      _selectedIndex = null;
      _activeTab = -1;
    });
    if (cachedUrl == null) {
      // Resolve in the background and patch the URL in once it arrives so
      // the canvas swaps from gradient to photo without blocking the user.
      PexelsCacheService.resolve(t).then((url) {
        if (mounted && url != null) {
          setState(() => _bgNetworkUrl = url);
        }
      });
    }
  }

  Future<void> _changeBackground() async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _BgPickerSheet(
        onMemoryPicked: (bytes) async {
          Navigator.pop(context);
          _snapshot();
          setState(() {
            _bgMemory = bytes;
            _bgAsset = null;
            _bgNetworkUrl = null;
          });
        },
      ),
    );
  }

  Future<void> _exportAndPreview() async {
    AppLog.event('export_started',
        params: {'elements': _elements.length, 'auto': widget.autoExport});
    final prevSel = _selectedIndex;
    setState(() => _selectedIndex = null);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final boundary = _canvasKey.currentContext!.findRenderObject()
            as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final bytes = byteData!.buffer.asUint8List();

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PreviewScreen(imageBytes: bytes)),
          );
        }
      } catch (e, s) {
        AppLog.error(e, s, reason: 'canvas export to PNG failed');
        if (mounted) {
          setState(() => _selectedIndex = prevSel);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${tr('export_failed')}: $e')),
          );
        }
      }
    });
  }

  // ── Add-text dialog ────────────────────────────────────────────────────────

  void _showAddTextDialog() {
    String text = '';
    Color color = Colors.white;
    double fontSize = 28;
    String fontFamily = 'Poppins';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, ss) => AlertDialog(
          title: Text(tr('add_text')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: tr('enter_message'),
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  onChanged: (v) => text = v,
                ),
                const SizedBox(height: 12),
                Text(tr('font_language'),
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: AppFonts.options.map((f) {
                    return ChoiceChip(
                      label: Text(f['label']!,
                          style:
                              TextStyle(fontFamily: f['name'], fontSize: 12)),
                      selected: fontFamily == f['name'],
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                          color: fontFamily == f['name']
                              ? Colors.white
                              : AppColors.textDark),
                      onSelected: (_) => ss(() => fontFamily = f['name']!),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(tr('colour'),
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: kPresetColors.map((c) {
                    final sel = color.toARGB32() == c.toARGB32();
                    return GestureDetector(
                      onTap: () => ss(() => color = c),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                sel ? AppColors.primary : Colors.grey.shade400,
                            width: sel ? 3 : 1.5,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(tr('size'),
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
                Slider(
                  value: fontSize,
                  min: 12,
                  max: 72,
                  divisions: 30,
                  label: '${fontSize.toInt()} pt',
                  onChanged: (v) => ss(() => fontSize = v),
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(tr('cancel'))),
            ElevatedButton(
              onPressed: () {
                if (text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final sz = _canvasSize;
                _addText(TextElement(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  position: Offset(sz * 0.08, sz * 0.38),
                  text: text.trim(),
                  fontSize: fontSize,
                  color: color,
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  hasShadow: true,
                ));
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white),
              child: Text(tr('add')),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final selectedText =
        _selectedIndex != null && _elements[_selectedIndex!] is TextElement
            ? _elements[_selectedIndex!] as TextElement
            : null;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      // Let the scaffold shrink when the keyboard opens so the Text panel
      // (and its TextField) slides above the keyboard instead of being
      // hidden behind it. The canvas compresses temporarily, which is fine.
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(tr('edit_greeting'),
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(Icons.undo,
                color: _canUndo ? Colors.white : Colors.grey.shade600),
            onPressed: _canUndo ? _undo : null,
            tooltip: tr('undo'),
          ),
          IconButton(
            icon: const Icon(Icons.image_outlined, color: Colors.white70),
            onPressed: _changeBackground,
            tooltip: tr('change_background'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: _exportAndPreview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(tr('next'), style: const TextStyle(fontSize: 14)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Canvas ───────────────────────────────────────────────────
          Expanded(
            child: Container(
              color: Colors.grey[900],
              child: Center(
                child: CanvasArea(
                  repaintKey: _canvasKey,
                  size: _canvasSize,
                  bgMemory: _bgMemory,
                  bgAsset: _bgAsset,
                  bgNetworkUrl: _bgNetworkUrl,
                  bgColor1: _bgColor1,
                  bgColor2: _bgColor2,
                  selectedFrame: _selectedFrame,
                  frameOpacity: _frameOpacity,
                  brightness: _brightness,
                  contrast: _contrast,
                  warmth: _warmth,
                  elements: _elements,
                  selectedIndex: _selectedIndex,
                  onBackgroundTap: _deselect,
                  onElementTap: _selectElement,
                  onElementUpdate: _updateTransform,
                  onElementDoubleTap: (i) {
                    if (_elements[i] is TextElement) {
                      setState(() {
                        _selectedIndex = i;
                        _activeTab = 0;
                      });
                    }
                  },
                ),
              ),
            ),
          ),

          // ── Active panel ─────────────────────────────────────────────
          if (_activeTab >= 0)
            Container(
              color: Colors.white,
              height: _panelHeight,
              child: _buildPanel(selectedText),
            ),

          // ── Tab bar ──────────────────────────────────────────────────
          _buildTabBar(),
        ],
      ),
    );
  }

  double get _panelHeight {
    switch (_activeTab) {
      case 0:
        return 190;
      case 1:
        return 175;
      case 2:
        return _selectedFrame != null ? 150 : 104;
      case 3:
        return 200;
      case 4:
        return 110;
      default:
        return 0;
    }
  }

  Widget _buildPanel(TextElement? selectedText) {
    switch (_activeTab) {
      case 0: // Text
        if (selectedText != null) {
          return TextEditPanel(
            element: selectedText,
            onUpdate: _updateText,
            onDelete: _deleteSelected,
          );
        }
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tr('tap_text_hint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _showAddTextDialog,
                icon: const Icon(Icons.add, size: 18),
                label: Text(tr('add_text')),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white),
              ),
            ],
          ),
        );

      case 1: // Stickers
        return StickerPanel(onStickerSelected: _addSticker);

      case 2: // Frames
        return FramePanel(
          selectedFrame: _selectedFrame,
          opacity: _frameOpacity,
          onFrameSelected: (f) => setState(() => _selectedFrame = f),
          onOpacityChanged: (v) => setState(() => _frameOpacity = v),
        );

      case 3: // Filters
        return FilterPanel(
          brightness: _brightness,
          contrast: _contrast,
          warmth: _warmth,
          onBrightnessChanged: (v) => setState(() => _brightness = v),
          onContrastChanged: (v) => setState(() => _contrast = v),
          onWarmthChanged: (v) => setState(() => _warmth = v),
          onReset: () => setState(() {
            _brightness = 0.0;
            _contrast = 1.0;
            _warmth = 0.0;
          }),
        );

      case 4: // Templates
        return TemplatePanel(onTemplateSelected: _applyTemplate);

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTabBar() {
    const tabs = [
      (Icons.text_fields, 'tab_text'),
      (Icons.emoji_emotions_outlined, 'tab_stickers'),
      (Icons.photo_size_select_actual_outlined, 'tab_frames'),
      (Icons.tune, 'tab_filters'),
      (Icons.grid_view_rounded, 'tab_templates'),
    ];

    final bottomPad = MediaQuery.of(context).viewPadding.bottom;
    return Container(
      color: const Color(0xFF1E1E1E),
      padding: EdgeInsets.only(bottom: bottomPad),
      child: SizedBox(
        height: 70,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(tabs.length, (i) {
            final active = _activeTab == i;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => _activeTab = _activeTab == i ? -1 : i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tabs[i].$1,
                        size: 26,
                        color: active ? AppColors.primary : Colors.grey),
                    const SizedBox(height: 4),
                    Text(tr(tabs[i].$2),
                        style: TextStyle(
                          fontSize: 12,
                          color: active ? AppColors.primary : Colors.grey,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal,
                        )),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ── Bottom sheet: pick a new background without leaving the editor ───────────

class _BgPickerSheet extends StatelessWidget {
  final Function(Uint8List bytes) onMemoryPicked;

  const _BgPickerSheet({required this.onMemoryPicked});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Text(tr('change_background'),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          // Camera & Gallery row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _SheetBtn(
                    icon: Icons.camera_alt_outlined,
                    label: tr('camera'),
                    color: const Color(0xFF1565C0),
                    onTap: () async {
                      final b = await ImageService.captureFromCamera();
                      if (b != null) onMemoryPicked(b);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SheetBtn(
                    icon: Icons.photo_library_outlined,
                    label: tr('gallery'),
                    color: const Color(0xFF6A1B9A),
                    onTap: () async {
                      final b = await ImageService.pickFromGallery();
                      if (b != null) onMemoryPicked(b);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SheetBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SheetBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      );
}
