import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../services/locale_service.dart';

class FilterPanel extends StatelessWidget {
  final double brightness;
  final double contrast;
  final double warmth;
  final Function(double) onBrightnessChanged;
  final Function(double) onContrastChanged;
  final Function(double) onWarmthChanged;
  final VoidCallback onReset;

  const FilterPanel({
    super.key,
    required this.brightness,
    required this.contrast,
    required this.warmth,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onWarmthChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Column(
          children: [
            _FilterRow(
              icon: '☀️',
              label: tr('brightness'),
              value: brightness,
              min: -0.5,
              max: 0.5,
              neutral: 0.0,
              onChanged: onBrightnessChanged,
            ),
            _FilterRow(
              icon: '◑',
              label: tr('contrast'),
              value: contrast,
              min: 0.5,
              max: 2.0,
              neutral: 1.0,
              onChanged: onContrastChanged,
            ),
            _FilterRow(
              icon: '🌡️',
              label: tr('warmth'),
              value: warmth,
              min: 0.0,
              max: 1.0,
              neutral: 0.0,
              onChanged: onWarmthChanged,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh, size: 15),
                label: Text(tr('reset'), style: const TextStyle(fontSize: 13)),
                style: TextButton.styleFrom(foregroundColor: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final double neutral;
  final Function(double) onChanged;

  const _FilterRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.neutral,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isChanged = (value - neutral).abs() > 0.01;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text('$icon $label', style: const TextStyle(fontSize: 13)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            isChanged ? value.toStringAsFixed(1) : '—',
            style: TextStyle(
              fontSize: 11,
              color: isChanged ? AppColors.primary : Colors.grey,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
