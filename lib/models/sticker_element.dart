import 'package:flutter/material.dart';
import 'canvas_element.dart';

class StickerElement extends CanvasElement {
  final String emoji;
  final double baseSize;

  const StickerElement({
    required super.id,
    required super.position,
    super.scale,
    super.rotation,
    super.isSelected,
    required this.emoji,
    this.baseSize = 48.0,
  });

  @override
  ElementType get type => ElementType.sticker;

  @override
  StickerElement withSelection(bool selected) => copyWith(isSelected: selected);

  @override
  StickerElement withTransform(
      {Offset? position, double? scale, double? rotation}) {
    return copyWith(position: position, scale: scale, rotation: rotation);
  }

  StickerElement copyWith({
    Offset? position,
    double? scale,
    double? rotation,
    bool? isSelected,
    String? emoji,
    double? baseSize,
  }) {
    return StickerElement(
      id: id,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      isSelected: isSelected ?? this.isSelected,
      emoji: emoji ?? this.emoji,
      baseSize: baseSize ?? this.baseSize,
    );
  }
}
