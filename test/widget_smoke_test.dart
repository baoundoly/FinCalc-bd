import 'package:fincalc_bd/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FinCalc app splash renders', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FinCalcApp()));
    expect(find.text('FinCalc BD'), findsOneWidget);
    expect(find.text('Smart Financial Tools for Bangladesh'), findsOneWidget);
  });
}
