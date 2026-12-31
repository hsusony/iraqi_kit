// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iraqi_kit/iraqi_kit.dart';

Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );

void main() {
  testWidgets('DinarField groups, reports and spells the amount', (t) async {
    final seen = <int?>[];
    await show(t, DinarField(onChanged: seen.add));

    await t.enterText(find.byType(TextField), '٢٥٠٠٠');
    await t.pump();
    expect(find.text('25,000'), findsOneWidget);
    expect(find.text('خمسة وعشرون ألف دينار'), findsOneWidget);

    await t.enterText(find.byType(TextField), '');
    await t.pump();
    expect(find.text('خمسة وعشرون ألف دينار'), findsNothing);
    expect(seen, [25000, null]);
  });

  testWidgets('DinarField shows its first amount and an error', (t) async {
    await show(t, const DinarField(initialAmount: 1000, errorText: 'خطأ'));
    expect(find.text('1,000'), findsOneWidget);
    expect(find.text('خطأ'), findsOneWidget);
  });

  testWidgets('CashCounter adds up and compares', (t) async {
    var counts = <int, int>{};
    await show(
      t,
      CashCounter(expected: 60000, onChanged: (value) => counts = value),
    );
    expect(find.text('ناقص'), findsOneWidget);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(dinarNotes.length));

    await t.enterText(fields.at(0), '١'); // 50,000
    await t.pump();
    expect(counts, {50000: 1});
    expect(find.text('ناقص'), findsOneWidget);
    // Both the 10,000 note and the missing amount.
    expect(find.text('10,000 د.ع'), findsNWidgets(2));

    await t.enterText(fields.at(2), '1'); // 10,000
    await t.pump();
    expect(find.text('مطابق'), findsOneWidget);

    await t.enterText(fields.at(6), '2'); // 250
    await t.pump();
    expect(find.text('زائد'), findsOneWidget);
    expect(counts, {50000: 1, 10000: 1, 250: 2});
    expect(sumNotes(counts), 60500);

    await t.enterText(fields.at(6), '0');
    await t.pump();
    expect(counts, {50000: 1, 10000: 1});
  });

  testWidgets('CashCounter refuses text that is not a count', (t) async {
    await show(t, const CashCounter(initialCounts: {1000: 3}));
    final field = find.byType(TextField).at(4);
    for (final text in ['3a', '-3', '123456']) {
      await t.enterText(field, text);
      await t.pump();
      expect(
          find.descendant(of: field, matching: find.text('3')), findsOneWidget);
    }
    expect(find.text('المتوقع'), findsNothing);
  });

  testWidgets('CashCounter fits a small phone with large text', (t) async {
    t.view.physicalSize = const Size(320, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await show(
      t,
      const CashCounter(
        expected: 1,
        initialCounts: {50000: 99999},
        labels: CashCounterLabels.english,
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.text('Over'), findsOneWidget);
  });
}
