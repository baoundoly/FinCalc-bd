import 'dart:convert';

import 'package:flutter/services.dart';

class TaxService {
  List<Map<String, num>> _slabs = [];

  Future<void> loadSlabs() async {
    final data = await rootBundle.loadString('assets/config/tax_slabs.json');
    final raw = jsonDecode(data) as List<dynamic>;
    _slabs = raw.map<Map<String, num>>((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return m.map<String, num>((k, v) {
        if (v is num) return MapEntry(k, v);
        if (v is String) {
          final parsed = num.tryParse(v);
          return MapEntry(k, parsed ?? 0);
        }
        return MapEntry(k, 0);
      });
    }).toList();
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
