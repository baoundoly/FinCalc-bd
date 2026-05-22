import 'package:flutter/material.dart';

import '../../models/calculator_module.dart';
import '../calculator_screen.dart';

Widget calculatorScreenForModule(CalculatorModule module) {
  switch (module.id) {
    case 'tax':
      return TaxCalculatorScreen(module: module);
    case 'vat':
      return VatCalculatorScreen(module: module);
    case 'zakat':
      return ZakatCalculatorScreen(module: module);
    case 'emi':
      return EmiCalculatorScreen(module: module);
    case 'loan':
      return LoanCalculatorScreen(module: module);
    case 'fd':
      return FdCalculatorScreen(module: module);
    case 'dps':
      return DpsCalculatorScreen(module: module);
    case 'investment':
      return InvestmentCalculatorScreen(module: module);
    default:
      return CalculatorScreen(module: module);
  }
}

class TaxCalculatorScreen extends StatelessWidget {
  const TaxCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class VatCalculatorScreen extends StatelessWidget {
  const VatCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class ZakatCalculatorScreen extends StatelessWidget {
  const ZakatCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class EmiCalculatorScreen extends StatelessWidget {
  const EmiCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class LoanCalculatorScreen extends StatelessWidget {
  const LoanCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class FdCalculatorScreen extends StatelessWidget {
  const FdCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class DpsCalculatorScreen extends StatelessWidget {
  const DpsCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}

class InvestmentCalculatorScreen extends StatelessWidget {
  const InvestmentCalculatorScreen({super.key, required this.module});

  final CalculatorModule module;

  @override
  Widget build(BuildContext context) => CalculatorScreen(module: module);
}
