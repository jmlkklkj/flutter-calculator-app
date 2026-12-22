import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/calculation_record.dart';

/// Exception thrown when an expression cannot be parsed or evaluated.
class CalculationException implements Exception {
  const CalculationException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum _TokenType {
  number,
  plus,
  minus,
  multiply,
  divide,
  power,
  percent,
  factorial,
  leftParen,
  rightParen,
  identifier,
  eof,
}

class _Token {
  const _Token(this.type, this.lexeme);

  final _TokenType type;
  final String lexeme;
}

/// Pure-Dart expression parser and evaluator supporting arithmetic,
/// parentheses, implicit multiplication, percentages, and scientific functions.
class ExpressionEvaluator {
  const ExpressionEvaluator();

  static const Set<String> _functions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'ln',
    'log',
    'sqrt',
  };

  /// Evaluates [expression] and returns the numeric value.
  ///
  /// Throws a [CalculationException] for syntax errors, division by zero,
  /// domain errors, or non-finite results.
  double evaluate(String expression, {bool useDegrees = true}) {
    final normalized = _normalizeExpression(expression);
    if (normalized.isEmpty) {
      throw const CalculationException('Empty expression');
    }

    final closed = _autoCloseParentheses(normalized);
    final tokens = _tokenize(closed);
    final parser = _Parser(tokens, useDegrees: useDegrees);
    final value = parser.parse();

    if (value.isNaN) {
      throw const CalculationException('Invalid input');
    }
    if (value.isInfinite) {
      throw const CalculationException('Result too large');
    }
    return value == 0 ? 0.0 : value;
  }

  /// Normalizes display glyphs and ASCII aliases into canonical tokens.
  String _normalizeExpression(String input) {
    return input
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('×', '*')
        .replaceAll('·', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('√', 'sqrt')
        .replaceAll('²', '^2');
  }

  String _autoCloseParentheses(String expr) {
    var depth = 0;
    for (var i = 0; i < expr.length; i++) {
      final ch = expr[i];
      if (ch == '(') {
        depth++;
      } else if (ch == ')') {
        if (depth > 0) depth--;
      }
    }
    if (depth <= 0) return expr;
    return expr + (')' * depth);
  }

  List<_Token> _tokenize(String input) {
    final tokens = <_Token>[];
    var i = 0;

    while (i < input.length) {
      final ch = input[i];

      if (_isDigit(ch) || ch == '.') {
        final start = i;
        var hasDot = false;
        while (i < input.length && (_isDigit(input[i]) || input[i] == '.')) {
          if (input[i] == '.') {
            if (hasDot) {
              throw const CalculationException('Invalid number');
            }
            hasDot = true;
          }
          i++;
        }
        // Scientific notation like 1.5e+10 or 3e-4.
        if (i < input.length &&
            (input[i] == 'e' || input[i] == 'E') &&
            i + 1 < input.length) {
          final next = input[i + 1];
          if (_isDigit(next) ||
              ((next == '+' || next == '-') &&
                  i + 2 < input.length &&
                  _isDigit(input[i + 2]))) {
            i++;
            if (input[i] == '+' || input[i] == '-') i++;
            while (i < input.length && _isDigit(input[i])) {
              i++;
            }
          }
        }
        final lexeme = input.substring(start, i);
        if (lexeme == '.' || double.tryParse(lexeme) == null) {
          throw const CalculationException('Invalid number');
        }
        tokens.add(_Token(_TokenType.number, lexeme));
        continue;
      }

      if (ch == 'π') {
        tokens.add(const _Token(_TokenType.identifier, 'π'));
        i++;
        continue;
      }

      if (_isLetter(ch)) {
        final start = i;
        while (i < input.length && _isLetter(input[i])) {
          i++;
        }
        final ident = input.substring(start, i);
        if (ident == 'e' || ident == 'pi' || _functions.contains(ident)) {
          tokens.add(_Token(_TokenType.identifier, ident));
        } else {
          throw CalculationException('Unknown symbol "$ident"');
        }
        continue;
      }

      switch (ch) {
        case '+':
          tokens.add(const _Token(_TokenType.plus, '+'));
        case '-':
          tokens.add(const _Token(_TokenType.minus, '-'));
        case '*':
          tokens.add(const _Token(_TokenType.multiply, '*'));
        case '/':
          tokens.add(const _Token(_TokenType.divide, '/'));
        case '^':
          tokens.add(const _Token(_TokenType.power, '^'));
        case '%':
          tokens.add(const _Token(_TokenType.percent, '%'));
        case '!':
          tokens.add(const _Token(_TokenType.factorial, '!'));
        case '(':
          tokens.add(const _Token(_TokenType.leftParen, '('));
        case ')':
          tokens.add(const _Token(_TokenType.rightParen, ')'));
        default:
          throw CalculationException('Invalid character "$ch"');
      }
      i++;
    }

    tokens.add(const _Token(_TokenType.eof, ''));
    return tokens;
  }

  static bool _isDigit(String ch) =>
      ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57;

  static bool _isLetter(String ch) {
    final code = ch.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}

class _EvalResult {
  const _EvalResult(this.value, {this.isPercent = false});

  final double value;
  final bool isPercent;
}

class _Parser {
  _Parser(this.tokens, {required this.useDegrees});

  final List<_Token> tokens;
  final bool useDegrees;
  int _pos = 0;

  _Token get _current => tokens[_pos];

  _Token _advance() {
    final token = tokens[_pos];
    if (_pos < tokens.length - 1) _pos++;
    return token;
  }

  double parse() {
    final result = _parseExpression();
    if (_current.type != _TokenType.eof) {
      throw const CalculationException('Invalid expression');
    }
    return result;
  }

  double _parseExpression() {
    var left = _parseTerm().value;

    while (_current.type == _TokenType.plus ||
        _current.type == _TokenType.minus) {
      final op = _advance().type;
      final right = _parseTerm();

      // Intuitive calculator percentage behavior:
      // e.g. 200 + 10% -> 200 + 20 = 220, 200 - 10% -> 200 - 20 = 180.
      final rhsValue = right.isPercent ? left * right.value : right.value;
      left = op == _TokenType.plus ? left + rhsValue : left - rhsValue;
    }
    return left;
  }

  _EvalResult _parseTerm() {
    var result = _parseUnary();

    while (true) {
      if (_current.type == _TokenType.multiply) {
        _advance();
        final rhs = _parseUnary();
        result = _EvalResult(result.value * rhs.value);
      } else if (_current.type == _TokenType.divide) {
        _advance();
        final rhs = _parseUnary();
        if (rhs.value == 0) {
          throw const CalculationException('Cannot divide by zero');
        }
        result = _EvalResult(result.value / rhs.value);
      } else if (_startsImplicitMultiplication(_current.type)) {
        final rhs = _parseUnary();
        result = _EvalResult(result.value * rhs.value);
      } else {
        break;
      }
    }
    return result;
  }

  bool _startsImplicitMultiplication(_TokenType type) {
    return type == _TokenType.leftParen ||
        type == _TokenType.identifier ||
        type == _TokenType.number;
  }

  _EvalResult _parseUnary() {
    if (_current.type == _TokenType.plus) {
      _advance();
      return _parseUnary();
    }
    if (_current.type == _TokenType.minus) {
      _advance();
      final operand = _parseUnary();
      return _EvalResult(-operand.value, isPercent: operand.isPercent);
    }
    return _parsePower();
  }

  _EvalResult _parsePower() {
    final base = _parsePostfix();
    if (_current.type == _TokenType.power) {
      _advance();
      final exponent = _parseUnary();
      final val = math.pow(base.value, exponent.value).toDouble();
      if (val.isNaN) {
        throw const CalculationException('Invalid input');
      }
      if (val.isInfinite) {
        throw const CalculationException('Result too large');
      }
      return _EvalResult(val);
    }
    return base;
  }

  _EvalResult _parsePostfix() {
    var result = _parsePrimary();
    while (_current.type == _TokenType.percent ||
        _current.type == _TokenType.factorial) {
      final op = _advance().type;
      if (op == _TokenType.percent) {
        result = _EvalResult(result.value / 100.0, isPercent: true);
      } else {
        result = _EvalResult(_factorial(result.value));
      }
    }
    return result;
  }

  _EvalResult _parsePrimary() {
    final token = _current;

    if (token.type == _TokenType.number) {
      _advance();
      return _EvalResult(double.parse(token.lexeme));
    }

    if (token.type == _TokenType.leftParen) {
      _advance();
      if (_current.type == _TokenType.rightParen) {
        throw const CalculationException('Empty parentheses');
      }
      final value = _parseExpression();
      if (_current.type != _TokenType.rightParen) {
        throw const CalculationException('Missing ")"');
      }
      _advance();
      return _EvalResult(value);
    }

    if (token.type == _TokenType.identifier) {
      _advance();
      if (token.lexeme == 'π' || token.lexeme == 'pi') {
        return const _EvalResult(math.pi);
      }
      if (token.lexeme == 'e') {
        return const _EvalResult(math.e);
      }

      if (_current.type != _TokenType.leftParen) {
        throw CalculationException('Expected "(" after ${token.lexeme}');
      }
      _advance();
      final arg = _parseExpression();
      if (_current.type != _TokenType.rightParen) {
        throw const CalculationException('Missing ")"');
      }
      _advance();
      return _EvalResult(_applyFunction(token.lexeme, arg));
    }

    throw const CalculationException('Incomplete expression');
  }

  double _applyFunction(String name, double arg) {
    final toRad = useDegrees ? math.pi / 180.0 : 1.0;
    final fromRad = useDegrees ? 180.0 / math.pi : 1.0;

    switch (name) {
      case 'sin':
        final v = math.sin(arg * toRad);
        return v.abs() < 1e-12 ? 0.0 : v;
      case 'cos':
        final v = math.cos(arg * toRad);
        return v.abs() < 1e-12 ? 0.0 : v;
      case 'tan':
        if (useDegrees && (arg.remainder(180).abs() - 90).abs() < 1e-12) {
          throw const CalculationException('Undefined');
        }
        final v = math.tan(arg * toRad);
        if (v.abs() > 1e14) throw const CalculationException('Undefined');
        return v.abs() < 1e-12 ? 0.0 : v;
      case 'asin':
        if (arg < -1 || arg > 1) {
          throw const CalculationException('Invalid input');
        }
        return math.asin(arg) * fromRad;
      case 'acos':
        if (arg < -1 || arg > 1) {
          throw const CalculationException('Invalid input');
        }
        return math.acos(arg) * fromRad;
      case 'atan':
        return math.atan(arg) * fromRad;
      case 'ln':
        if (arg <= 0) throw const CalculationException('Invalid input');
        return math.log(arg);
      case 'log':
        if (arg <= 0) throw const CalculationException('Invalid input');
        return math.log(arg) / math.ln10;
      case 'sqrt':
        if (arg < 0) throw const CalculationException('Invalid input');
        return math.sqrt(arg);
      default:
        throw CalculationException('Unknown function "$name"');
    }
  }

  double _factorial(double n) {
    if (n < 0 || n.isNaN || (n - n.roundToDouble()).abs() > 1e-12) {
      throw const CalculationException('Invalid factorial');
    }
    final intValue = n.round();
    if (intValue > 170) {
      throw const CalculationException('Result too large');
    }
    var acc = 1.0;
    for (var i = 2; i <= intValue; i++) {
      acc *= i;
    }
    return acc;
  }
}

/// Formats numeric results cleanly without floating-point artifacts.
class NumberFormatter {
  const NumberFormatter._();

  /// Returns a plain numeric string without thousands separators,
  /// suitable for placing back into an editable expression.
  static String toRawString(double value) {
    if (value == 0) return '0';
    final abs = value.abs();

    if (abs >= 1e12 || abs < 1e-9) {
      var exp = value.toStringAsExponential(8);
      exp = exp.replaceFirstMapped(
        RegExp(r'(\.\d*?)0+e'),
        (m) => '${m.group(1)}e',
      );
      exp = exp.replaceFirst('.e', 'e');
      return exp;
    }

    // Use 12 significant digits to eliminate artifacts like 0.30000000000000004
    // and 1234567.8899999999 while preserving precision.
    var formatted = value.toStringAsPrecision(12);
    if (formatted.contains('e') || formatted.contains('E')) {
      formatted = double.parse(formatted).toString();
    }
    if (formatted.contains('.')) {
      formatted = formatted.replaceFirst(RegExp(r'0+$'), '');
      formatted = formatted.replaceFirst(RegExp(r'\.$'), '');
    }
    if (formatted == '-0') return '0';
    return formatted;
  }

  /// Adds thousands separators to integers and decimal values for display.
  static String formatDisplay(double value) {
    final raw = toRawString(value);
    if (raw.contains('e') || raw.contains('E')) return raw;
    return addGroupingSeparators(raw);
  }

  /// Inserts commas into standalone numeric literals inside an expression string.
  static String formatExpression(String expression) {
    if (expression.isEmpty) return '';
    return expression.replaceAllMapped(
      RegExp(r'\d+(?:\.\d*)?'),
      (match) => addGroupingSeparators(match.group(0)!),
    );
  }

  static String addGroupingSeparators(String numeric) {
    final isNegative = numeric.startsWith('-');
    final body = isNegative ? numeric.substring(1) : numeric;
    final dotIndex = body.indexOf('.');
    final intPart = dotIndex == -1 ? body : body.substring(0, dotIndex);
    final fracPart = dotIndex == -1 ? '' : body.substring(dotIndex);

    if (intPart.length <= 3) return numeric;

    final buffer = StringBuffer();
    if (isNegative) buffer.write('-');
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }
    buffer.write(fracPart);
    return buffer.toString();
  }
}

/// Manages calculator state, expression editing, live evaluation, and history.
class CalculatorController extends ChangeNotifier {
  CalculatorController({this._evaluator = const ExpressionEvaluator()});

  static const int _maxHistoryLength = 50;
  static const String _binaryOperators = '+−×÷^';

  final ExpressionEvaluator _evaluator;

  String _expression = '';
  String _preview = '';
  String? _errorMessage;
  bool _justEvaluated = false;
  bool _isScientific = false;
  bool _useDegrees = true;
  final List<CalculationRecord> _history = [];

  String get expression => _expression;
  String get formattedExpression =>
      _expression.isEmpty ? '0' : NumberFormatter.formatExpression(_expression);
  String get preview => _preview;
  String? get errorMessage => _errorMessage;
  bool get justEvaluated => _justEvaluated;
  bool get isScientific => _isScientific;
  bool get useDegrees => _useDegrees;
  bool get hasExpression => _expression.isNotEmpty;
  List<CalculationRecord> get history => List.unmodifiable(_history);

  void inputDigit(String digit) {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = digit;
      _justEvaluated = false;
      _updatePreview();
      notifyListeners();
      return;
    }

    // Avoid redundant leading zeros like "00" or "+00".
    final currentNumber = _currentNumberToken();
    if (currentNumber == '0') {
      _expression = _expression.substring(0, _expression.length - 1) + digit;
    } else if (_endsWithPostfixOrCloseParen()) {
      _expression += '×$digit';
    } else {
      _expression += digit;
    }
    _updatePreview();
    notifyListeners();
  }

  void inputDecimal() {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = '0.';
      _justEvaluated = false;
      _updatePreview();
      notifyListeners();
      return;
    }

    final currentNumber = _currentNumberToken();
    if (currentNumber.contains('.')) return;

    if (_expression.isEmpty || _endsWithOperatorOrOpenParen()) {
      _expression += '0.';
    } else if (_endsWithPostfixOrCloseParen()) {
      _expression += '×0.';
    } else {
      _expression += '.';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputOperator(String op) {
    final normalized = _normalizeOperator(op);
    if (normalized == null) return;

    _errorMessage = null;
    _justEvaluated = false;

    if (_expression.isEmpty) {
      if (normalized == '−') {
        _expression = '−';
        _updatePreview();
        notifyListeners();
      }
      return;
    }

    // Allow negative sign after '(' or '^' for negative exponents/arguments.
    final last = _expression[_expression.length - 1];
    if (last == '(' && normalized != '−') return;
    if (last == '−' && _expression.length == 1) return;

    if (_binaryOperators.contains(last)) {
      if (last == '^' && normalized == '−') {
        _expression += normalized;
      } else {
        // Avoid replacing '^(−' if user already typed unary minus.
        if (_expression.length >= 2 &&
            last == '−' &&
            _expression[_expression.length - 2] == '^') {
          _expression =
              _expression.substring(0, _expression.length - 2) + normalized;
        } else {
          _expression =
              _expression.substring(0, _expression.length - 1) + normalized;
        }
      }
    } else {
      _expression += normalized;
    }
    _updatePreview();
    notifyListeners();
  }

  void inputPercent() {
    _errorMessage = null;
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_binaryOperators.contains(last) || last == '(') return;
    _justEvaluated = false;
    _expression += '%';
    _updatePreview();
    notifyListeners();
  }

  void inputFactorial() {
    _errorMessage = null;
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_binaryOperators.contains(last) || last == '(') return;
    _justEvaluated = false;
    _expression += '!';
    _updatePreview();
    notifyListeners();
  }

  void inputSquare() {
    _errorMessage = null;
    if (_expression.isEmpty) return;
    final last = _expression[_expression.length - 1];
    if (_binaryOperators.contains(last) || last == '(') return;
    _justEvaluated = false;
    _expression += '^2';
    _updatePreview();
    notifyListeners();
  }

  void inputReciprocal() {
    _errorMessage = null;
    if (_expression.isEmpty) {
      _expression = '1÷(';
    } else if (_justEvaluated) {
      _expression = '1÷($_expression)';
      _justEvaluated = false;
    } else {
      _expression += '1÷(';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputConstant(String constant) {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = constant;
      _justEvaluated = false;
    } else if (_expression.isEmpty || _endsWithOperatorOrOpenParen()) {
      _expression += constant;
    } else {
      _expression += '×$constant';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputFunction(String fnName) {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = '$fnName(';
      _justEvaluated = false;
    } else if (_expression.isEmpty || _endsWithOperatorOrOpenParen()) {
      _expression += '$fnName(';
    } else {
      _expression += '×$fnName(';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputSmartParenthesis() {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = '(';
      _justEvaluated = false;
      _updatePreview();
      notifyListeners();
      return;
    }

    final openCount = '('.allMatches(_expression).length;
    final closeCount = ')'.allMatches(_expression).length;
    final last = _expression.isEmpty ? '' : _expression[_expression.length - 1];

    if (openCount > closeCount &&
        last.isNotEmpty &&
        !_binaryOperators.contains(last) &&
        last != '(') {
      _expression += ')';
    } else if (_expression.isEmpty ||
        _binaryOperators.contains(last) ||
        last == '(') {
      _expression += '(';
    } else {
      _expression += '×(';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputOpenParen() {
    _errorMessage = null;
    if (_justEvaluated) {
      _expression = '(';
      _justEvaluated = false;
    } else if (_expression.isEmpty || _endsWithOperatorOrOpenParen()) {
      _expression += '(';
    } else {
      _expression += '×(';
    }
    _updatePreview();
    notifyListeners();
  }

  void inputCloseParen() {
    _errorMessage = null;
    final openCount = '('.allMatches(_expression).length;
    final closeCount = ')'.allMatches(_expression).length;
    if (openCount <= closeCount) return;
    final last = _expression.isEmpty ? '' : _expression[_expression.length - 1];
    if (last.isEmpty || _binaryOperators.contains(last) || last == '(') return;
    _justEvaluated = false;
    _expression += ')';
    _updatePreview();
    notifyListeners();
  }

  void toggleSign() {
    _errorMessage = null;
    if (_expression.isEmpty) {
      _expression = '−';
      notifyListeners();
      return;
    }

    if (_justEvaluated) {
      _expression = _expression.startsWith('−')
          ? _expression.substring(1)
          : '−$_expression';
      _justEvaluated = false;
      _updatePreview();
      notifyListeners();
      return;
    }

    // Wrap or unwrap the trailing numeric literal with (−...
    final match = RegExp(r'\(−([^()]+)$').firstMatch(_expression);
    if (match != null) {
      _expression =
          _expression.substring(0, match.start) + match.group(1)!;
      _updatePreview();
      notifyListeners();
      return;
    }

    final numMatch = RegExp(r'(\d+(?:\.\d*)?|π|e)$').firstMatch(_expression);
    if (numMatch != null) {
      if (numMatch.start == 0) {
        _expression = '−${numMatch.group(1)!}';
      } else if (numMatch.start == 1 && _expression[0] == '−') {
        _expression = numMatch.group(1)!;
      } else {
        _expression =
            '${_expression.substring(0, numMatch.start)}(−${numMatch.group(1)!}';
      }
      _updatePreview();
      notifyListeners();
    } else if (_expression == '−') {
      _expression = '';
      _updatePreview();
      notifyListeners();
    }
  }

  void backspace() {
    _errorMessage = null;
    if (_expression.isEmpty) return;
    _justEvaluated = false;

    // Delete multi-character function tokens like "sin(" or "sqrt(" in one tap.
    const fnPrefixes = [
      'asin(',
      'acos(',
      'atan(',
      'sqrt(',
      'sin(',
      'cos(',
      'tan(',
      'log(',
      'ln(',
    ];
    for (final fn in fnPrefixes) {
      if (_expression.endsWith(fn)) {
        _expression = _expression.substring(0, _expression.length - fn.length);
        _updatePreview();
        notifyListeners();
        return;
      }
    }

    _expression = _expression.substring(0, _expression.length - 1);
    _updatePreview();
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _preview = '';
    _errorMessage = null;
    _justEvaluated = false;
    notifyListeners();
  }

  void evaluate() {
    if (_expression.isEmpty) return;

    // Don't evaluate a lone unary minus or trailing binary operator silently.
    try {
      final value = _evaluator.evaluate(_expression, useDegrees: _useDegrees);
      final raw = NumberFormatter.toRawString(value);
      final formatted = NumberFormatter.formatDisplay(value);
      final displayExpr = _balanceParensForDisplay(
        NumberFormatter.formatExpression(_expression),
      );

      if (_expression != raw && _expression != raw.replaceAll('-', '−')) {
        _history.insert(
          0,
          CalculationRecord(
            expression: displayExpr,
            result: formatted,
            rawResult: raw,
            timestamp: DateTime.now(),
          ),
        );
        if (_history.length > _maxHistoryLength) {
          _history.removeLast();
        }
      }

      _expression = raw.replaceAll('-', '−');
      _preview = '';
      _errorMessage = null;
      _justEvaluated = true;
    } on CalculationException catch (e) {
      _errorMessage = e.message;
      _preview = '';
    }
    notifyListeners();
  }

  void toggleScientific() {
    _isScientific = !_isScientific;
    notifyListeners();
  }

  void toggleAngleMode() {
    _useDegrees = !_useDegrees;
    _updatePreview();
    notifyListeners();
  }

  void recallHistory(CalculationRecord record) {
    _errorMessage = null;
    _expression = record.rawResult.replaceAll('-', '−');
    _preview = '';
    _justEvaluated = true;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  void _updatePreview() {
    if (_expression.isEmpty) {
      _preview = '';
      return;
    }
    try {
      final value = _evaluator.evaluate(_expression, useDegrees: _useDegrees);
      final raw = NumberFormatter.toRawString(value);
      final formatted = NumberFormatter.formatDisplay(value);
      final normalizedExpr = _expression
          .replaceAll('−', '-')
          .replaceAll(',', '');

      // Avoid echoing a plain literal number as its own preview.
      if (normalizedExpr == raw || formatted == formattedExpression) {
        _preview = '';
      } else {
        _preview = formatted;
      }
    } on CalculationException {
      _preview = '';
    }
  }

  String _balanceParensForDisplay(String expr) {
    var depth = 0;
    for (var i = 0; i < expr.length; i++) {
      if (expr[i] == '(') {
        depth++;
      } else if (expr[i] == ')' && depth > 0) {
        depth--;
      }
    }
    return depth > 0 ? expr + (')' * depth) : expr;
  }

  String? _normalizeOperator(String op) {
    switch (op) {
      case '+':
        return '+';
      case '-':
      case '−':
        return '−';
      case '*':
      case '×':
        return '×';
      case '/':
      case '÷':
        return '÷';
      case '^':
        return '^';
      default:
        return null;
    }
  }

  String _currentNumberToken() {
    final match = RegExp(r'(\d*\.?\d*)$').firstMatch(_expression);
    return match?.group(1) ?? '';
  }

  bool _endsWithOperatorOrOpenParen() {
    if (_expression.isEmpty) return false;
    final last = _expression[_expression.length - 1];
    return _binaryOperators.contains(last) || last == '(';
  }

  bool _endsWithPostfixOrCloseParen() {
    if (_expression.isEmpty) return false;
    final last = _expression[_expression.length - 1];
    return last == ')' ||
        last == '%' ||
        last == '!' ||
        last == 'π' ||
        last == 'e';
  }
}
