import 'package:flutter/material.dart';

class IntensitySlider extends StatelessWidget {
  final double value;
  final Function(double) onChanged;

  const IntensitySlider({
    required this.value,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Morph Intensity: ${(value * 100).toInt()}%',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
        Slider(
          value: value,
          min: 0.0,
          max: 1.0,
          divisions: 100,
          activeColor: Colors.blue,
          inactiveColor: Colors.white24,
          onChanged: onChanged,
        ),
      ],
    );
  }
}