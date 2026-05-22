import 'package:fincalc_bd/services/tax_service.dart';
import 'package:fincalc_bd/utils/calculators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final taxService = TaxService();

  test('VAT exclusive calculation produces correct total', () {
    final result = calculateModule('vat', {'amount': 1000, 'rate': 15, 'ait': 5, 'inclusive': 0}, taxService);
    expect(result.values['VAT Amount']!.toStringAsFixed(2), '150.00');
    expect(result.values['Total Amount']!.toStringAsFixed(2), '1150.00');
  });

  test('EMI calculation returns non-zero monthly payment', () {
    final result = calculateModule('emi', {'loan': 100000, 'rate': 12, 'months': 12, 'inclusive': 0}, taxService);
    expect(result.values['Monthly EMI']!, greaterThan(0));
    expect(result.values['Total Payment']!, greaterThan(result.values['Principal']!));
  });

  test('Zakat calculation uses 2.5 percent', () {
    final result = calculateModule('zakat', {
      'goldWeight': 4,
      'goldPrice': 12500,
      'silverWeight': 10,
      'silverPrice': 165,
      'cash': 30000,
      'bank': 40000,
      'business': 10000,
      'investment': 5000,
      'loan': 10000,
      'inclusive': 0,
    }, taxService);
    expect(result.values['Gold Asset Value']!.toStringAsFixed(2), '50000.00');
    expect(result.values['Silver Asset Value']!.toStringAsFixed(2), '1650.00');
    expect(result.values['Zakat Payable']!.toStringAsFixed(2), '3166.25');
  });

  test('Zakat supports direct asset amounts for backward compatibility', () {
    final result = calculateModule('zakat', {
      'gold': 50000,
      'silver': 20000,
      'cash': 30000,
      'bank': 40000,
      'business': 10000,
      'investment': 5000,
      'loan': 10000,
      'inclusive': 0,
    }, taxService);
    expect(result.values['Gold Asset Value']!.toStringAsFixed(2), '50000.00');
    expect(result.values['Zakat Payable']!.toStringAsFixed(2), '3625.00');
  });
}
