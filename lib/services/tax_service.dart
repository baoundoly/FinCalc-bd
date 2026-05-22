import 'dart:convert';

import 'package:flutter/services.dart';

class TaxService {
  List<Map<String, num>> _slabs = [];

  Future<void> loadSlabs() async {
    final data = await rootBundle.loadString('assets/config/tax_slabs.json');
    _slabs = List<Map<String, num>>.from(jsonDecode(data) as List);
  }

  double calculate(double taxableIncome) {
    if (_slabs.isEmpty) return 0;
    double remaining = taxableIncome;
    double prev = 0;
    double tax = 0;
    for (final slab in _slabs) {
      final upTo = slab['up_to']!.toDouble();
      final rate = slab['rate']!.toDouble();
      if (remaining <= 0) break;
      if (upTo < 0) {
        tax += remaining * rate;
        break;
      }
      final width = (upTo - prev).clamp(0, remaining);
      tax += width * rate;
      remaining -= width;
      prev = upTo;
    }
    return tax;
  }
}
