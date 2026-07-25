import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../models/text_element.dart';
import '../../utils/constants.dart';
import '../../services/locale_service.dart';

class TextEditPanel extends StatefulWidget {
  final TextElement element;
  final Function(TextElement updated) onUpdate;
  final VoidCallback onDelete;

  const TextEditPanel({
    super.key,
    required this.element,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<TextEditPanel> createState() => _TextEditPanelState();
}

class _TextEditPanelState extends State<TextEditPanel> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.element.text);
  }

  @override
  void didUpdateWidget(TextEditPanel old) {
    super.didUpdateWidget(old);
    if (old.element.id != widget.element.id) {
      _ctrl.text = widget.element.text;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _upd(TextElement el) => widget.onUpdate(el);

  void _pickColor(Color current, Function(Color) onPicked) {
    Color temp = current;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tr('pick_colour')),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: current,
            onColorChanged: (c) => temp = c,
            enableAlpha: false,
            hexInputBar: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              onPicked(temp);
              Navigator.pop(context);
            },
            child: Text(tr('apply')),
          ),
        ],
      ),
    );
  }

  void _pickSize(TextElement el) {
    double tmp = el.fontSize;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, ss) => AlertDialog(
          title: Text(tr('font_size')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${tmp.toInt()} pt',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              Slider(
                value: tmp,
                min: 10,
                max: 80,
                divisions: 70,
                label: '${tmp.toInt()}',
                onChanged: (v) => ss(() => tmp = v),
                activeColor: AppColors.primary,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _upd(el.copyWith(fontSize: tmp));
                Navigator.pop(ctx);
              },
              child: Text(tr('apply')),
            ),
          ],
        ),
      ),
    );
  }

  void _pickFont(TextElement el) {
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(tr('font_language')),
        children: AppFonts.options.map((f) {
          return SimpleDialogOption(
            onPressed: () {
              _upd(el.copyWith(fontFamily: f['name']));
              Navigator.pop(context);
            },
            child: Text(f['label']!,
                style: TextStyle(fontFamily: f['name'], fontSize: 16)),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Text field ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: TextField(
                controller: _ctrl,
                decoration: InputDecoration(
                  hintText: tr('enter_text'),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                maxLines: 2,
                onChanged: (v) => _upd(el.copyWith(text: v)),
              ),
            ),

            // ── Style chips ─────────────────────────────────────────────────
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  _Chip(
                      label: '${tr('size')}: ${el.fontSize.toInt()}',
                      onTap: () => _pickSize(el)),
                  _Chip(label: el.fontFamily, onTap: () => _pickFont(el)),
                  _ToggleChip(
                    label: 'B',
                    active: el.fontWeight == FontWeight.bold,
                    bold: true,
                    onTap: () => _upd(el.copyWith(
                      fontWeight: el.fontWeight == FontWeight.bold
                          ? FontWeight.normal
                          : FontWeight.bold,
                    )),
                  ),
                  _ToggleChip(
                    label: 'I',
                    active: el.isItalic,
                    italic: true,
                    onTap: () => _upd(el.copyWith(isItalic: !el.isItalic)),
                  ),
                  _ToggleChip(
                    label: tr('shadow'),
                    active: el.hasShadow,
                    onTap: () => _upd(el.copyWith(hasShadow: !el.hasShadow)),
                  ),
                  // Three explicit alignment buttons — tapping one sets that
                  // alignment directly (much clearer than a single cycling chip
                  // that confused users about what the label meant).
                  _IconToggleChip(
                    icon: Icons.format_align_left,
                    active: el.textAlign == TextAlign.left,
                    onTap: () =>
                        _upd(el.copyWith(textAlign: TextAlign.left)),
                  ),
                  _IconToggleChip(
                    icon: Icons.format_align_center,
                    active: el.textAlign == TextAlign.center,
                    onTap: () =>
                        _upd(el.copyWith(textAlign: TextAlign.center)),
                  ),
                  _IconToggleChip(
                    icon: Icons.format_align_right,
                    active: el.textAlign == TextAlign.right,
                    onTap: () =>
                        _upd(el.copyWith(textAlign: TextAlign.right)),
                  ),
                  _ToggleChip(
                    label: tr('delete'),
                    active: false,
                    danger: true,
                    onTap: widget.onDelete,
                  ),
                ],
              ),
            ),

            // ── Colour row ──────────────────────────────────────────────────
            SizedBox(
              height: 54,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                children: [
                  // Text colour picker
                  GestureDetector(
                    onTap: () => _pickColor(
                        el.color, (c) => _upd(el.copyWith(color: c))),
                    child: _ColourDot(
                        color: el.color,
                        label: tr('text_label'),
                        selected: false),
                  ),
                  const SizedBox(width: 4),
                  // Background colour picker
                  GestureDetector(
                    onTap: () => _pickColor(
                      el.bgColor == Colors.transparent
                          ? Colors.black54
                          : el.bgColor,
                      (c) => _upd(el.copyWith(bgColor: c)),
                    ),
                    child: _ColourDot(
                      color: el.bgColor == Colors.transparent
                          ? Colors.grey.shade300
                          : el.bgColor,
                      label: tr('box_label'),
                      selected: el.bgColor != Colors.transparent,
                    ),
                  ),
                  if (el.bgColor != Colors.transparent)
                    GestureDetector(
                      onTap: () =>
                          _upd(el.copyWith(bgColor: Colors.transparent)),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 2, top: 2),
                        child: Icon(Icons.close, size: 14, color: Colors.red),
                      ),
                    ),
                  const SizedBox(width: 6),
                  // Preset palette
                  for (final c in kPresetColors)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => _upd(el.copyWith(color: c)),
                        child: _ColourDot(
                          color: c,
                          selected: el.color.toARGB32() == c.toARGB32(),
                        ),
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

// ── Small reusable chip widgets ─────────────────────────────────────────────

class _Chip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      );
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool bold;
  final bool italic;
  final bool danger;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.active,
    this.bold = false,
    this.italic = false,
    this.danger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: danger
                ? Colors.red.shade50
                : active
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: danger
                  ? Colors.red.shade200
                  : active
                      ? AppColors.primary
                      : AppColors.divider,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              color: danger
                  ? Colors.red
                  : active
                      ? AppColors.primary
                      : AppColors.textDark,
            ),
          ),
        ),
      );
}

/// Icon-only toggle chip used for the three alignment buttons. Tap sets the
/// alignment directly (no cycling) and the active state is highlighted.
class _IconToggleChip extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _IconToggleChip({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withValues(alpha: 0.15)
                : AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.divider,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? AppColors.primary : AppColors.textDark,
          ),
        ),
      );
}

class _ColourDot extends StatelessWidget {
  final Color color;
  final String? label;
  final bool selected;

  const _ColourDot({required this.color, this.label, required this.selected});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.primary : Colors.grey.shade400,
                width: selected ? 2.5 : 1.5,
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 2)
              ],
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 1),
            // Lock text scaling on this tiny indicator label so accessibility
            // text-scale settings don't overflow the fixed-height strip.
            Text(label!,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 8, color: Colors.grey)),
          ],
        ],
      );
}
