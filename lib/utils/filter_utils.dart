import 'package:flutter/material.dart';

class FilterUtils {
  // brightness: -0.5 to 0.5 (0 = no change)
  // contrast:    0.5 to 2.0 (1.0 = no change)
  // warmth:      0.0 to 1.0 (0 = no change)
  static ColorFilter combined({
    double brightness = 0.0,
    double contrast = 1.0,
    double warmth = 0.0,
  }) {
    final b = brightness * 255;
    final c = contrast;
    final t = 128 * (1.0 - c);
    final rBoost = warmth * 30.0;
    final bCut = warmth * 25.0;

    return ColorFilter.matrix([
      c + warmth * 0.1,
      0,
      0,
      0,
      t + b + rBoost,
      0,
      c,
      0,
      0,
      t + b,
      0,
      0,
      c - warmth * 0.1,
      0,
      t + b - bCut,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  static bool isDefault({
    required double brightness,
    required double contrast,
    required double warmth,
  }) =>
      brightness == 0.0 && contrast == 1.0 && warmth == 0.0;
}
