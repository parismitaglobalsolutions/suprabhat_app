import 'package:flutter/material.dart';
import '../../services/pexels_cache_service.dart';
import '../../utils/templates_data.dart';
import '../../utils/constants.dart';

class TemplatePanel extends StatelessWidget {
  final Function(TemplateItem template) onTemplateSelected;

  const TemplatePanel({super.key, required this.onTemplateSelected});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: kTemplates.length,
      itemBuilder: (_, i) => _TemplateTile(
        template: kTemplates[i],
        onTap: () => onTemplateSelected(kTemplates[i]),
      ),
    );
  }
}

/// Single 68×68 template thumbnail in the editor's bottom Template tab.
/// Renders the cached Pexels image (or the gradient placeholder while it
/// resolves) so picking a template feels instant if we've cached it before.
class _TemplateTile extends StatefulWidget {
  final TemplateItem template;
  final VoidCallback onTap;
  const _TemplateTile({required this.template, required this.onTap});

  @override
  State<_TemplateTile> createState() => _TemplateTileState();
}

class _TemplateTileState extends State<_TemplateTile> {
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

  void _syncFromCache() {
    if (!mounted) return;
    final cached = PexelsCacheService.cached(widget.template.id);
    setState(() => _imageUrl = cached);
    if (cached == null) {
      PexelsCacheService.resolve(widget.template).then((u) {
        if (mounted && u != null) setState(() => _imageUrl = u);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.template;
    final preview = t.texts.isNotEmpty ? t.texts.first : null;
    return GestureDetector(
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: _imageUrl == null
                    ? LinearGradient(
                        colors: [t.color1, t.color2],
                        begin: t.gradientBegin,
                        end: t.gradientEnd,
                      )
                    : null,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_imageUrl != null)
                    Image.network(
                      _imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient:
                              LinearGradient(colors: [t.color1, t.color2]),
                        ),
                      ),
                    ),
                  if (_imageUrl != null)
                    Container(color: Colors.black.withValues(alpha: 0.18)),
                  if (preview != null)
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        // Slice by codepoints — substring() can split
                        // surrogate pairs (e.g. emoji) → malformed UTF-16.
                        preview.content.runes.length > 12
                            ? '${String.fromCharCodes(preview.content.runes.take(12))}…'
                            : preview.content,
                        style: TextStyle(
                          fontFamily: preview.fontFamily,
                          fontSize: 8,
                          color: preview.color,
                          fontWeight: preview.fontWeight,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 2),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(t.name,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
