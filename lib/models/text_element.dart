import 'package:flutter/material.dart';
import 'canvas_element.dart';

class TextElement extends CanvasElement {
  final String text;
  final double fontSize;
  final Color color;
  final String fontFamily;
  final TextAlign textAlign;
  final FontWeight fontWeight;
  final bool isItalic;
  final bool hasShadow;
  final Color bgColor; // Colors.transparent = no background box

  const TextElement({
    required super.id,
    required super.position,
    super.scale,
    super.rotation,
    super.isSelected,
    required this.text,
    this.fontSize = 24.0,
    this.color = Colors.white,
    this.fontFamily = 'Poppins',
    this.textAlign = TextAlign.center,
    this.fontWeight = FontWeight.bold,
    this.isItalic = false,
    this.hasShadow = true,
    this.bgColor = Colors.transparent,
  });

  @override
  ElementType get type => ElementType.text;

  @override
  TextElement withSelection(bool selected) => copyWith(isSelected: selected);

  @override
  TextElement withTransform(
      {Offset? position, double? scale, double? rotation}) {
    return copyWith(position: position, scale: scale, rotation: rotation);
  }

  TextElement copyWith({
    Offset? position,
    double? scale,
    double? rotation,
    bool? isSelected,
    String? text,
    double? fontSize,
    Color? color,
    String? fontFamily,
    TextAlign? textAlign,
    FontWeight? fontWeight,
    bool? isItalic,
    bool? hasShadow,
    Color? bgColor,
  }) {
    return TextElement(
      id: id,
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      isSelected: isSelected ?? this.isSelected,
      text: text ?? this.text,
      fontSize: fontSize ?? this.fontSize,
      color: color ?? this.color,
      fontFamily: fontFamily ?? this.fontFamily,
      textAlign: textAlign ?? this.textAlign,
      fontWeight: fontWeight ?? this.fontWeight,
      isItalic: isItalic ?? this.isItalic,
      hasShadow: hasShadow ?? this.hasShadow,
      bgColor: bgColor ?? this.bgColor,
    );
  }
}
