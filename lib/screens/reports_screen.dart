import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      'Track expenses weekly to improve savings.',
      'Ramadan Zakat reminder: review eligible assets before month end.',
      'Tax deadline reminder: prepare income documents early.',
      'Use favorite calculators for one-tap access.',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Tips')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(tips[i]),
          ),
        ),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemCount: tips.length,
      ),
    );
  }
}
