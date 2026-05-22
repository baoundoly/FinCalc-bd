import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../storage/hive_boxes.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<dynamic>(HiveBoxes.taxHistory).listenable(),
      builder: (context, _, __) {
        final items = <({String box, int key, Map map})>[];
        for (final boxName in HiveBoxes.allHistory) {
          if (_filter != 'all' && _filter != boxName) continue;
          final box = Hive.box<dynamic>(boxName);
          for (final k in box.keys) {
            final v = (box.get(k) as Map?)?.cast<dynamic, dynamic>() ?? {};
            final title = (v['title'] ?? '').toString().toLowerCase();
            if (_query.isNotEmpty && !title.contains(_query.toLowerCase())) continue;
            items.add((box: boxName, key: k as int, map: v));
          }
        }
        items.sort((a, b) => '${b.map['createdAt']}'.compareTo('${a.map['createdAt']}'));

        return Scaffold(
          appBar: AppBar(title: const Text('History')),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search history'), onChanged: (v) => setState(() => _query = v)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _filter,
                  items: const [DropdownMenuItem(value: 'all', child: Text('All Modules')), ...[
                    DropdownMenuItem(value: HiveBoxes.taxHistory, child: Text('Tax')),
                    DropdownMenuItem(value: HiveBoxes.vatHistory, child: Text('VAT')),
                    DropdownMenuItem(value: HiveBoxes.zakatHistory, child: Text('Zakat')),
                    DropdownMenuItem(value: HiveBoxes.emiHistory, child: Text('EMI')),
                    DropdownMenuItem(value: HiveBoxes.loanHistory, child: Text('Loan')),
                    DropdownMenuItem(value: HiveBoxes.fdHistory, child: Text('FD')),
                    DropdownMenuItem(value: HiveBoxes.dpsHistory, child: Text('DPS')),
                    DropdownMenuItem(value: HiveBoxes.investmentHistory, child: Text('Investment')),
                  ]],
                  onChanged: (v) => setState(() => _filter = v ?? 'all'),
                ),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final amount = (item.map['values'] as Map?)?.values.lastOrNull ?? 0;
                  return Dismissible(
                    key: Key('${item.box}-${item.key}'),
                    background: Container(color: Colors.redAccent),
                    onDismissed: (_) => Hive.box<dynamic>(item.box).delete(item.key),
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.analytics)),
                      title: Text('${item.map['title'] ?? 'Calculation'}'),
                      subtitle: Text('${item.map['createdAt'] ?? ''}'),
                      trailing: Text('৳ ${double.tryParse('$amount')?.toStringAsFixed(2) ?? '0.00'}'),
                    ),
                  );
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}
