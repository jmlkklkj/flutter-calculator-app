import 'dart:math' as math;

import 'package:calculator_app/logic/calculator_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const evaluator = ExpressionEvaluator();

  group('ExpressionEvaluator', () {
    test('evaluates basic arithmetic with precedence', () {
      expect(evaluator.evaluate('2 + 3 × 4'), 14);
      expect(evaluator.evaluate('(2 + 3) × 4'), 20);
      expect(evaluator.evaluate('10 − 4 ÷ 2'), 8);
      expect(evaluator.evaluate('0.1 + 0.2'), closeTo(0.3, 1e-12));
    });

    test('supports implicit multiplication and nested parentheses', () {
      expect(evaluator.evaluate('2(3+4)'), 14);
      expect(evaluator.evaluate('(2+3)(4+5)'), 45);
      expect(evaluator.evaluate('2π'), closeTo(2 * math.pi, 1e-12));
      expect(evaluator.evaluate('2√(9)'), 6);
      expect(evaluator.evaluate('((2+3)×2'), 10); // auto-closed parens
    });

    test('handles unary minus and right-associative powers', () {
      expect(evaluator.evaluate('−5 + 3'), -2);
      expect(evaluator.evaluate('2^3^2'), 512);
      expect(evaluator.evaluate('2^−3'), closeTo(0.125, 1e-12));
      expect(evaluator.evaluate('−2^2'), -4);
    });

    test('applies intuitive calculator percentage semantics', () {
      expect(evaluator.evaluate('50%'), 0.5);
      expect(evaluator.evaluate('200 + 10%'), 220);
      expect(evaluator.evaluate('200 − 10%'), 180);
      expect(evaluator.evaluate('200 × 10%'), 20);
    });

    test('evaluates scientific functions in degrees and radians', () {
      expect(evaluator.evaluate('sin(30)', useDegrees: true), closeTo(0.5, 1e-12));
      expect(evaluator.evaluate('cos(60)', useDegrees: true), closeTo(0.5, 1e-12));
      expect(evaluator.evaluate('tan(45)', useDegrees: true), closeTo(1.0, 1e-12));
      expect(evaluator.evaluate('sin(π÷2)', useDegrees: false), closeTo(1.0, 1e-12));
      expect(evaluator.evaluate('ln(e)'), closeTo(1.0, 1e-12));
      expect(evaluator.evaluate('log(1000)'), closeTo(3.0, 1e-12));
      expect(evaluator.evaluate('√(144)'), 12);
      expect(evaluator.evaluate('5!'), 120);
      expect(evaluator.evaluate('0!'), 1);
    });

    test('throws descriptive errors for invalid inputs', () {
      expect(
        () => evaluator.evaluate('10 ÷ 0'),
        throwsA(isA<CalculationException>().having(
          (e) => e.message,
          'message',
          'Cannot divide by zero',
        )),
      );
      expect(
        () => evaluator.evaluate('√(−4)'),
        throwsA(isA<CalculationException>()),
      );
      expect(
        () => evaluator.evaluate('tan(90)', useDegrees: true),
        throwsA(isA<CalculationException>()),
      );
      expect(
        () => evaluator.evaluate('log(0)'),
        throwsA(isA<CalculationException>()),
      );
      expect(
        () => evaluator.evaluate('(−2)!'),
        throwsA(isA<CalculationException>()),
      );
    });
  });

  group('NumberFormatter', () {
    test('eliminates floating point artifacts and adds commas', () {
      expect(NumberFormatter.formatDisplay(0.1 + 0.2), '0.3');
      expect(NumberFormatter.formatDisplay(1234567.89), '1,234,567.89');
      expect(NumberFormatter.formatDisplay(-0.0), '0');
      expect(NumberFormatter.formatExpression('1234+56789.5'), '1,234+56,789.5');
    });
  });

  group('CalculatorController', () {
    test('tracks live preview, evaluates, and saves history', () {
      final controller = CalculatorController();
      controller.inputDigit('1');
      controller.inputDigit('2');
      controller.inputOperator('+');
      controller.inputDigit('8');

      expect(controller.formattedExpression, '12+8');
      expect(controller.preview, '20');

      controller.evaluate();
      expect(controller.formattedExpression, '20');
      expect(controller.preview, '');
      expect(controller.history.length, 1);
      expect(controller.history.first.expression, '12+8');
      expect(controller.history.first.result, '20');

      // Chaining an operator after equals keeps the result.
      controller.inputOperator('×');
      controller.inputDigit('3');
      controller.evaluate();
      expect(controller.formattedExpression, '60');
      expect(controller.history.length, 2);
    });

    test('deletes function tokens cleanly with backspace', () {
      final controller = CalculatorController();
      controller.inputFunction('sin');
      expect(controller.expression, 'sin(');
      controller.backspace();
      expect(controller.expression, '');
    });

    test('starts fresh when typing a digit right after equals', () {
      final controller = CalculatorController();
      controller.inputDigit('9');
      controller.inputOperator('+');
      controller.inputDigit('1');
      controller.evaluate();
      expect(controller.expression, '10');

      controller.inputDigit('4');
      expect(controller.expression, '4');
    });

    test('recalls history entries and clears history', () {
      final controller = CalculatorController();
      controller.inputDigit('7');
      controller.inputOperator('×');
      controller.inputDigit('6');
      controller.evaluate();

      final record = controller.history.first;
      controller.clear();
      expect(controller.expression, '');

      controller.recallHistory(record);
      expect(controller.expression, '42');

      controller.clearHistory();
      expect(controller.history, isEmpty);
    });
  });
}
