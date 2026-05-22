import 'package:flutter/material.dart';

class CalculatorModule {
  const CalculatorModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.historyBox,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String historyBox;
}
