import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../providers/app_providers.dart';
import '../storage/hive_boxes.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final lang = ref.watch(languageProvider);
    final curr = ref.watch(currencyProvider);
    final pin = ref.watch(pinEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Appearance', [
            ListTile(
              title: const Text('Dark mode'),
              trailing: Switch(
                value: mode == ThemeMode.dark,
                onChanged: (v) => ref.read(themeModeProvider.notifier).set(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
          ]),
          _section('Language', [
            DropdownButtonFormField<String>(
              value: lang,
              decoration: const InputDecoration(labelText: 'Language'),
              items: const [DropdownMenuItem(value: 'en', child: Text('English')), DropdownMenuItem(value: 'bn', child: Text('Bangla'))],
              onChanged: (v) => ref.read(languageProvider.notifier).set(v ?? 'en'),
            ),
          ]),
          _section('Currency', [
            DropdownButtonFormField<String>(
              value: curr,
              decoration: const InputDecoration(labelText: 'Currency'),
              items: const [DropdownMenuItem(value: 'BDT', child: Text('BDT')), DropdownMenuItem(value: 'USD', child: Text('USD'))],
              onChanged: (v) => ref.read(currencyProvider.notifier).set(v ?? 'BDT'),
            ),
          ]),
          _section('Security', [
            SwitchListTile.adaptive(
              value: pin,
              title: const Text('PIN Lock (optional)'),
              onChanged: (v) => ref.read(pinEnabledProvider.notifier).set(v),
            )
          ]),
          _section('Data Management', [
            ListTile(
              title: const Text('Reset local data'),
              trailing: const Icon(Icons.delete_forever),
              onTap: () async {
                for (final box in HiveBoxes.allHistory) {
                  await Hive.box<dynamic>(box).clear();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Local data cleared')));
                }
              },
            )
          ]),
          _section('About', const [
            ListTile(title: Text('FinCalc BD v1.0.0')),
            ListTile(title: Text('Privacy policy: fully offline, no cloud sync')),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ]),
        ),
      );
}
