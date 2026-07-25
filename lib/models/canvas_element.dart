import 'package:flutter/material.dart';

enum ElementType { text, sticker }

abstract class CanvasElement {
  final String id;
  final Offset position;
  final double scale;
  final double rotation;
  final bool isSelected;

  const CanvasElement({
    required this.id,
    required this.position,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.isSelected = false,
  });

  ElementType get type;

  CanvasElement withSelection(bool selected);

  CanvasElement withTransform({
    Offset? position,
    double? scale,
    double? rotation,
  });
}
