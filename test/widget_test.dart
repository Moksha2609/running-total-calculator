import 'package:calculator_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keypad calculates and clears on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CalculatorApp());
    for (final key in ['2', '+', '3', '×', '4', '=']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
    expect(find.text('20'), findsOneWidget);
    await tester.tap(find.text('AC'));
    await tester.pump();
    expect(find.text('0'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme changes while calculator input remains', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.tap(find.text('7'));
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(CalculatorScreen));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.text('7'), findsWidgets);
  });
}
