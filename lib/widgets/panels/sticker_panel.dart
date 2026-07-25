import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class StickerPanel extends StatefulWidget {
  final Function(String emoji) onStickerSelected;

  const StickerPanel({super.key, required this.onStickerSelected});

  @override
  State<StickerPanel> createState() => _StickerPanelState();
}

class _StickerPanelState extends State<StickerPanel> {
  String _activeCategory = StickerData.categories.keys.first;

  @override
  Widget build(BuildContext context) {
    final stickers = StickerData.categories[_activeCategory]!;
    return Column(
      children: [
        // Category tabs
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            children: StickerData.categories.keys.map((cat) {
              final active = cat == _activeCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(cat,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                          fontSize: 11,
                          color: active ? Colors.white : AppColors.textDark)),
                  selected: active,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.cardBg,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _activeCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),

        // Sticker grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: stickers.length,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => widget.onStickerSelected(stickers[i]),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child:
                      Text(stickers[i], style: const TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
