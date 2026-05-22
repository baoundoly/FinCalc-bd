import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_constants.dart';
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
  static const _voriFactor = 11.664;
  final _storage = HiveStorageService();
  final _taxService = TaxService();
  final _pdfService = PdfReportService();
  final _controllers = <String, TextEditingController>{};
  bool _inclusive = false;
  String _goldUnit = 'gram';
  String _silverUnit = 'gram';
  CalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _taxService.loadSlabs();
    for (final f in _fields(widget.module.id)) {
      _controllers[f.$1] = TextEditingController(text: f.$3.toString());
    }
    if (widget.module.id == 'zakat') {
      _controllers['goldPrice']?.text = _defaultMetalPrice('gold', _goldUnit).toStringAsFixed(2);
      _controllers['silverPrice']?.text = _defaultMetalPrice('silver', _silverUnit).toStringAsFixed(2);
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
        return [
          ('goldWeight', 'Gold weight', 0),
          ('goldPrice', 'Gold price', 0),
          ('silverWeight', 'Silver weight', 0),
          ('silverPrice', 'Silver price', 0),
          ('cash', 'Cash amount', 0),
          ('bank', 'Bank balance', 0),
          ('business', 'Business assets', 0),
          ('investment', 'Investments', 0),
          ('loan', 'Loan adjustment', 0),
        ];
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

  double _defaultMetalPrice(String metal, String unit) {
    final perGram = switch (metal) {
      'gold' => 12500.0,
      _ => 165.0,
    };
    return unit == 'vori' ? perGram * _voriFactor : perGram;
  }

  Color get _accentColor => widget.module.color;
  Color get _accentDark => widget.module.color.shiftLightness(-0.2);
  Color get _surfaceTint => widget.module.color.shiftLightness(0.36).withValues(alpha: 0.14);

  void _updateMetalUnit(String metal, String unit) {
    setState(() {
      if (metal == 'gold') {
        _goldUnit = unit;
      } else {
        _silverUnit = unit;
      }
      _controllers['${metal}Price']?.text = _defaultMetalPrice(metal, unit).toStringAsFixed(2);
    });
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.module.title),
        foregroundColor: Colors.white,
        backgroundColor: _accentColor,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _surfaceTint,
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [_accentColor, _accentDark]),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _accentColor.withValues(alpha: 0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    child: Icon(widget.module.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.module.title,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.module.subtitle,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.82)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_result != null) ...[
              ResultCard(
                title: _result!.title,
                amount: _result!.values.values.last,
                primaryColor: _accentColor,
                secondaryColor: _accentDark,
              ),
              const SizedBox(height: 12),
              PieBreakdownChart(values: _result!.values, baseColor: _accentColor),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: _accentColor, foregroundColor: Colors.white),
                    onPressed: _calculate,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Recalculate'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: _accentColor, side: BorderSide(color: _accentColor)),
                    onPressed: () => _pdfService.export(_result!),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Share PDF'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (widget.module.id == 'zakat') ...[
              _buildMetalSection(
                label: 'Gold',
                icon: Icons.workspace_premium,
                weightController: _controllers['goldWeight']!,
                priceController: _controllers['goldPrice']!,
                unit: _goldUnit,
                onUnitChanged: (value) => _updateMetalUnit('gold', value),
              ),
              const SizedBox(height: 12),
              _buildMetalSection(
                label: 'Silver',
                icon: Icons.auto_awesome,
                weightController: _controllers['silverWeight']!,
                priceController: _controllers['silverPrice']!,
                unit: _silverUnit,
                onUnitChanged: (value) => _updateMetalUnit('silver', value),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Offline default gold/silver prices are pre-filled. You can change them manually anytime.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
            ],
            for (final field in f.where((field) => !_isHandledByCustomSection(field.$1)))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _controllers[field.$1],
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: field.$2,
                    prefixIcon: Icon(Icons.currency_exchange, color: _accentColor),
                  ),
                ),
              ),
            if (widget.module.id == 'vat')
              SwitchListTile.adaptive(
                activeColor: _accentColor,
                value: _inclusive,
                title: const Text('VAT Inclusive Amount'),
                onChanged: (v) => setState(() => _inclusive = v),
              ),
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(colors: [_accentColor, _accentDark]),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _calculate,
                child: const Text('Calculate & Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isHandledByCustomSection(String key) => switch (key) {
        'goldWeight' || 'goldPrice' || 'silverWeight' || 'silverPrice' => true,
        _ => false,
      };

  Widget _buildMetalSection({
    required String label,
    required IconData icon,
    required TextEditingController weightController,
    required TextEditingController priceController,
    required String unit,
    required ValueChanged<String> onUnitChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentColor.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: _surfaceTint,
                child: Icon(icon, color: _accentColor),
              ),
              const SizedBox(width: 10),
              Text('$label asset', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '$label weight',
                    prefixIcon: Icon(Icons.scale, color: _accentColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<String>(
                  value: unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: const [
                    DropdownMenuItem(value: 'gram', child: Text('Gram')),
                    DropdownMenuItem(value: 'vori', child: Text('Vori')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      onUnitChanged(value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: '$label price per $unit',
              prefixIcon: Icon(Icons.sell, color: _accentColor),
            ),
          ),
        ],
      ),
    );
  }
}
