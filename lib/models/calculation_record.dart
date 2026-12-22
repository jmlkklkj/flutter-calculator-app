/// An immutable snapshot of a completed calculation for the history panel.
class CalculationRecord {
  const CalculationRecord({
    required this.expression,
    required this.result,
    required this.rawResult,
    required this.timestamp,
  });

  /// Formatted expression entered by the user (e.g. `12 × (4 + 3)`).
  final String expression;

  /// Human-readable formatted result (e.g. `84` or `1,234.5`).
  final String result;

  /// Plain numeric string suitable for reusing in new expressions (e.g. `1234.5`).
  final String rawResult;

  /// When the calculation was evaluated.
  final DateTime timestamp;
}
