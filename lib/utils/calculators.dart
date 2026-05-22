import '../models/calculation_result.dart';
import '../services/tax_service.dart';

CalculationResult calculateModule(String id, Map<String, double> i, TaxService taxService) {
  switch (id) {
    case 'tax':
      final gross = i['salary']! + i['business']! + i['rent']! + i['other']!;
      final rebate = i['rebate']! + i['insurance']! + i['pf']! + i['dps']!;
  final taxable = (gross - rebate).clamp(0, double.infinity).toDouble();
  final netTax = (taxService.calculate(taxable) - rebate * 0.15).clamp(0, double.infinity).toDouble();
      return CalculationResult(title: 'Income Tax Summary', values: {
        'Gross Income': gross,
        'Taxable Income': taxable,
        'Rebate': rebate,
        'Net Tax': netTax,
        'Monthly Estimate': netTax / 12,
      });
    case 'vat':
      final amount = i['amount']!;
      final rate = i['rate']! / 100;
      final vat = i['inclusive'] == 1 ? (amount * rate) / (1 + rate) : amount * rate;
      final base = i['inclusive'] == 1 ? amount - vat : amount;
      final total = i['inclusive'] == 1 ? amount : amount + vat;
      final deduction = total * (i['ait']! / 100);
      return CalculationResult(title: 'VAT Summary', values: {
        'Base Amount': base,
        'VAT Amount': vat,
        'Total Amount': total,
        'Tax Deduction': deduction,
        'Final Payable': total - deduction,
      });
    case 'zakat':
      final goldAsset = i.containsKey('goldWeight') ? (i['goldWeight']! * i['goldPrice']!) : (i['gold'] ?? 0);
      final silverAsset = i.containsKey('silverWeight') ? (i['silverWeight']! * i['silverPrice']!) : (i['silver'] ?? 0);
      final assets = goldAsset + silverAsset + i['cash']! + i['bank']! + i['business']! + i['investment']!;
      final eligible = (assets - i['loan']!).clamp(0, double.infinity).toDouble();
      final zakat = eligible * 0.025;
      return CalculationResult(title: 'Zakat Summary', values: {
        'Gold Asset Value': goldAsset,
        'Silver Asset Value': silverAsset,
        'Total Assets': assets,
        'Liabilities': i['loan']!,
        'Eligible Amount': eligible,
        'Zakat Payable': zakat,
      });
    case 'emi':
      final p = i['loan']!;
      final r = i['rate']! / (12 * 100);
      final n = i['months']!;
      final emi = r == 0 ? p / n : p * r * _pow(1 + r, n) / (_pow(1 + r, n) - 1);
      final total = emi * n;
      return CalculationResult(title: 'EMI Summary', values: {
        'Monthly EMI': emi,
        'Total Interest': total - p,
        'Total Payment': total,
        'Principal': p,
      });
    case 'loan':
      final principal = i['loan']! - i['down']!;
      final fee = principal * (i['fee']! / 100);
      final monthly = (principal + (principal * i['rate']! / 100)) / i['months']!;
      final total = monthly * i['months']! + fee;
      return CalculationResult(title: 'Loan Summary', values: {
        'Monthly Payment': monthly,
        'Interest Payable': total - principal,
        'Total Loan Cost': total,
        'Processing Fee': fee,
      });
    case 'fd':
      final p = i['deposit']!;
      final r = i['rate']! / 100;
      final t = i['years']!;
      final c = i['compound']!;
      final maturity = p * _pow(1 + r / c, c * t);
      return CalculationResult(title: 'FD Summary', values: {
        'Invested Amount': p,
        'Interest Earned': maturity - p,
        'Maturity Amount': maturity,
        'Years': t,
      });
    case 'dps':
      final p = i['monthly']!;
      final r = i['rate']! / (12 * 100);
      final n = i['months']!;
      final maturity = r == 0 ? p * n : p * ((_pow(1 + r, n) - 1) / r) * (1 + r);
      final total = p * n;
      return CalculationResult(title: 'DPS Summary', values: {
        'Total Deposit': total,
        'Interest Earned': maturity - total,
        'Final Maturity Amount': maturity,
      });
    default:
      final lump = i['lump']!;
      final monthly = i['monthly']!;
      final roi = i['rate']! / 100;
      final years = i['years']!;
      final inflated = i['inflation']! / 100;
      final future = roi == 0 ? lump + monthly * 12 * years : lump * _pow(1 + roi, years) + monthly * 12 * ((_pow(1 + roi, years) - 1) / roi);
      final adjusted = future / _pow(1 + inflated, years);
      return CalculationResult(title: 'Investment Summary', values: {
        'Invested Amount': lump + monthly * 12 * years,
        'Estimated Return': future - (lump + monthly * 12 * years),
        'Profit Earned': future - (lump + monthly * 12 * years),
        'Future Investment Value': adjusted,
      });
  }
}

double _pow(num b, num e) {
  var result = 1.0;
  for (var i = 0; i < e.round(); i++) {
    result *= b;
  }
  return result;
}
