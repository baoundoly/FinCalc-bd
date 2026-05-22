import 'package:flutter/material.dart';

import '../models/calculator_module.dart';
import '../storage/hive_boxes.dart';

const modules = [
  CalculatorModule(id: 'tax', title: 'Income Tax', subtitle: 'Bangladesh slab based', icon: Icons.receipt_long, color: Color(0xFF0A7F5A), historyBox: HiveBoxes.taxHistory),
  CalculatorModule(id: 'vat', title: 'VAT Calculator', subtitle: 'Inclusive / Exclusive VAT', icon: Icons.percent, color: Color(0xFF006A4E), historyBox: HiveBoxes.vatHistory),
  CalculatorModule(id: 'zakat', title: 'Zakat Calculator', subtitle: 'Nisab and 2.5% payable', icon: Icons.mosque, color: Color(0xFF146C94), historyBox: HiveBoxes.zakatHistory),
  CalculatorModule(id: 'emi', title: 'EMI Calculator', subtitle: 'Loan repayment planning', icon: Icons.credit_card, color: Color(0xFF3B82F6), historyBox: HiveBoxes.emiHistory),
  CalculatorModule(id: 'loan', title: 'Loan Calculator', subtitle: 'Flat and reducing balance', icon: Icons.account_balance, color: Color(0xFF8B5CF6), historyBox: HiveBoxes.loanHistory),
  CalculatorModule(id: 'fd', title: 'FD Calculator', subtitle: 'Maturity and earnings', icon: Icons.lock, color: Color(0xFFF59E0B), historyBox: HiveBoxes.fdHistory),
  CalculatorModule(id: 'dps', title: 'DPS Calculator', subtitle: 'Monthly savings projection', icon: Icons.savings, color: Color(0xFFEF4444), historyBox: HiveBoxes.dpsHistory),
  CalculatorModule(id: 'investment', title: 'Investment', subtitle: 'Future value growth', icon: Icons.trending_up, color: Color(0xFF10B981), historyBox: HiveBoxes.investmentHistory),
];
