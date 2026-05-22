import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_constants.dart';
import '../models/calculator_module.dart';
import '../providers/app_providers.dart';
import '../utils/modules.dart';
import '../widgets/dashboard_card.dart';
import 'calculators/split_calculator_screens.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteModulesProvider);
    final recent = ref.watch(recentModulesProvider);
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 210,
          pinned: true,
          backgroundColor: AppColors.primary,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
              decoration: const BoxDecoration(gradient: AppGradients.g1),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
                  Text('Welcome back', style: TextStyle(color: Colors.white70)),
                  Row(children: [Icon(Icons.search, color: Colors.white), SizedBox(width: 12), CircleAvatar(child: Icon(Icons.person))]),
                ]),
                const SizedBox(height: 10),
                const Text('FinCalc BD Dashboard', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(18)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _summary('Recent', '${recent.length}'),
                      _summary('Favorite', favorites.isEmpty ? 'None' : favorites.first),
                      _summary('Savings', '৳ 0'),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid.builder(
            itemCount: modules.length + 2,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 1),
            itemBuilder: (context, index) {
              if (index == modules.length) {
                final module = modules.first.copyWith(
                  id: 'history',
                  title: 'History',
                  subtitle: 'Saved calculations',
                  icon: Icons.history,
                  color: const Color(0xFF334155),
                );
                return DashboardCard(module: module, child: const HistoryScreen());
              }
              if (index == modules.length + 1) {
                final module = modules.first.copyWith(
                  id: 'settings',
                  title: 'Settings',
                  subtitle: 'App preferences',
                  icon: Icons.settings,
                  color: const Color(0xFF7C3AED),
                );
                return DashboardCard(module: module, child: const SettingsScreen());
              }
              final module = modules[index];
              return DashboardCard(module: module, child: calculatorScreenForModule(module));
            },
          ),
        )
      ],
    );
  }

  Widget _summary(String title, String value) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(title, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ]);
}

extension on CalculatorModule {
  CalculatorModule copyWith({String? id, String? title, String? subtitle, IconData? icon, Color? color}) => CalculatorModule(
        id: id ?? this.id,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        historyBox: historyBox,
      );
}
