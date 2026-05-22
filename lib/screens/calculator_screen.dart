import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/calculation_result.dart';
import '../models/calculator_module.dart';
import '../providers/app_providers.dart';
import '../services/pdf_report_service.dart';
import '../services/tax_service.dart';
import '../storage/hive_storage_service.dart';
import '../utils/calculators.dart';
import '../widgets/pie_breakdown_chart.dart';
import '../widgets/result_card.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _storage = HiveStorageService();
  final _taxService = TaxService();
  final _pdfService = PdfReportService();
  final _controllers = <String, TextEditingController>{};
  bool _inclusive = false;
  CalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _taxService.loadSlabs();
    for (final f in _fields(widget.module.id)) {
      _controllers[f.$1] = TextEditingController(text: f.$3.toString());
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<(String, String, double)> _fields(String id) {
    switch (id) {
      case 'tax':
        return [('salary', 'Salary income', 0), ('business', 'Business income', 0), ('rent', 'House rent income', 0), ('other', 'Other income', 0), ('rebate', 'Investment rebate', 0), ('insurance', 'Insurance rebate', 0), ('pf', 'Provident fund', 0), ('dps', 'DPS/FDR investment', 0)];
      case 'vat':
        return [('amount', 'Amount', 0), ('rate', 'VAT % (5,7.5,10,15 or custom)', 15), ('ait', 'AIT/Source tax %', 0)];
      case 'zakat':
        return [('gold', 'Gold assets', 0), ('silver', 'Silver assets', 0), ('cash', 'Cash amount', 0), ('bank', 'Bank balance', 0), ('business', 'Business assets', 0), ('investment', 'Investments', 0), ('loan', 'Loan adjustment', 0)];
      case 'emi':
        return [('loan', 'Loan amount', 0), ('rate', 'Interest rate (%)', 10), ('months', 'Tenure (months)', 12)];
      case 'loan':
        return [('loan', 'Loan amount', 0), ('rate', 'Interest rate (%)', 12), ('months', 'Tenure (months)', 12), ('fee', 'Processing fee (%)', 1), ('down', 'Down payment', 0)];
      case 'fd':
        return [('deposit', 'Deposit amount', 0), ('rate', 'Interest rate (%)', 8), ('years', 'Tenure (years)', 1), ('compound', 'Compounding / year (1/4/12)', 4)];
      case 'dps':
        return [('monthly', 'Monthly deposit', 0), ('rate', 'Interest rate (%)', 8), ('months', 'Duration (months)', 60)];
      default:
        return [('lump', 'Lump sum', 0), ('monthly', 'Monthly investment', 0), ('rate', 'ROI (%)', 10), ('years', 'Duration (years)', 5), ('inflation', 'Inflation (%)', 6)];
    }
  }

  Map<String, double> _input() {
    final m = <String, double>{};
    for (final e in _controllers.entries) {
      m[e.key] = double.tryParse(e.value.text) ?? 0;
    }
    m['inclusive'] = _inclusive ? 1 : 0;
    return m;
  }

  Future<void> _calculate() async {
    HapticFeedback.lightImpact();
    final result = calculateModule(widget.module.id, _input(), _taxService);
    await _storage.saveHistory(widget.module.historyBox, result.toMap(widget.module.id));
    if (!mounted) return;
    ref.read(recentModulesProvider.notifier).state = [widget.module.title, ...ref.read(recentModulesProvider)].take(5).toList();
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final f = _fields(widget.module.id);
    return Scaffold(
      appBar: AppBar(title: Text(widget.module.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_result != null) ...[
            ResultCard(title: _result!.title, amount: _result!.values.values.last),
            const SizedBox(height: 12),
            PieBreakdownChart(values: _result!.values),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton.icon(onPressed: _calculate, icon: const Icon(Icons.refresh), label: const Text('Recalculate')),
                OutlinedButton.icon(onPressed: () => _pdfService.export(_result!), icon: const Icon(Icons.picture_as_pdf), label: const Text('Share PDF')),
              ],
            ),
            const SizedBox(height: 12),
          ],
          for (final field in f)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _controllers[field.$1],
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: field.$2, prefixIcon: const Icon(Icons.currency_exchange)),
              ),
            ),
          if (widget.module.id == 'vat')
            SwitchListTile.adaptive(
              value: _inclusive,
              title: const Text('VAT Inclusive Amount'),
              onChanged: (v) => setState(() => _inclusive = v),
            ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(colors: [Color(0xFF006A4E), Color(0xFF0A7F5A)]),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52)),
              onPressed: _calculate,
              child: const Text('Calculate & Save'),
            ),
          ),
        ],
      ),
    );
  }
}
