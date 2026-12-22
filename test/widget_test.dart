import 'package:calculator_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('performs basic calculation with live preview and equals', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('calculator_expression')), findsOneWidget);
    expect(find.text('7×8'), findsOneWidget);
    expect(find.text('= 56'), findsOneWidget);

    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('calculator_expression')), findsOneWidget);
    final exprWidget = tester.widget<SelectableText>(
      find.byKey(const Key('calculator_expression')),
    );
    expect(exprWidget.data, '56');
    expect(find.text('7×8 ='), findsNWidgets(2));
    expect(find.byKey(const Key('calculator_preview')), findsNothing);
  });

  testWidgets('toggles scientific mode and computes square root', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const Key('toggle_scientific')));
    await tester.pumpAndSettle();

    expect(find.text('SCI'), findsOneWidget);
    await tester.tap(find.text('√'));
    await tester.tap(find.text('9'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsWidgets);
  });

  testWidgets('toggles theme and handles clear/backspace', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('4'));
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsWidgets);

    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    expect(find.text('AC'), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggle_theme')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });

  testWidgets('supports compact mobile layout and history sheet', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('9'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('6'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('history_button')));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(find.text('9+6 ='), findsWidgets);
    expect(find.text('15'), findsWidgets);
  });
}
