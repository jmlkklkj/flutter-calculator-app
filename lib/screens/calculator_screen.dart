import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../theme/calculator_theme.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';
import '../widgets/history_panel.dart';

/// Main responsive calculator screen supporting basic and scientific modes,
/// calculation history, keyboard input, and dark/light theme toggling.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorController _controller = CalculatorController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final char = event.character;

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _controller.evaluate();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _controller.backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.delete) {
      _controller.clear();
      return KeyEventResult.handled;
    }

    if (char == null || char.isEmpty) {
      return KeyEventResult.ignored;
    }

    if (char.length == 1 && RegExp(r'[0-9]').hasMatch(char)) {
      _controller.inputDigit(char);
      return KeyEventResult.handled;
    }

    switch (char) {
      case '.':
        _controller.inputDecimal();
        return KeyEventResult.handled;
      case '+':
        _controller.inputOperator('+');
        return KeyEventResult.handled;
      case '-':
        _controller.inputOperator('−');
        return KeyEventResult.handled;
      case '*':
      case 'x':
      case 'X':
        _controller.inputOperator('×');
        return KeyEventResult.handled;
      case '/':
        _controller.inputOperator('÷');
        return KeyEventResult.handled;
      case '^':
        _controller.inputOperator('^');
        return KeyEventResult.handled;
      case '%':
        _controller.inputPercent();
        return KeyEventResult.handled;
      case '!':
        _controller.inputFactorial();
        return KeyEventResult.handled;
      case '(':
        _controller.inputOpenParen();
        return KeyEventResult.handled;
      case ')':
        _controller.inputCloseParen();
        return KeyEventResult.handled;
      case '=':
        _controller.evaluate();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  void _openHistorySheet() {
    final palette = CalculatorPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.58,
              child: HistoryPanel(
                history: _controller.history,
                onSelect: (record) {
                  _controller.recallHistory(record);
                  Navigator.of(sheetContext).pop();
                },
                onClear: _controller.clearHistory,
              ),
            );
          },
        );
      },
    );
  }

  void _copyCurrentValue() {
    final text = _controller.preview.isNotEmpty
        ? _controller.preview.replaceAll(',', '')
        : _controller.expression.replaceAll(',', '').replaceAll('−', '-');
    final copyValue = text.isEmpty ? '0' : text;
    Clipboard.setData(ClipboardData(text: copyValue));
    HapticFeedback.lightImpact();

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Copied $copyValue'),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        width: 220,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorPalette.of(context);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (!_focusNode.hasFocus) _focusNode.requestFocus();
          },
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 780;
                final maxCalcHeight = constraints.maxHeight;

                if (isWide) {
                  final cardHeight = maxCalcHeight.clamp(560.0, 740.0);
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 790),
                        child: SizedBox(
                          height: cardHeight,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildShell(
                                  palette: palette,
                                  showHistoryButton: false,
                                  elevated: true,
                                ),
                              ),
                              const SizedBox(width: 18),
                              SizedBox(
                                width: 270,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: palette.surfaceBorder,
                                    ),
                                  ),
                                  child: HistoryPanel(
                                    history: _controller.history,
                                    onSelect: _controller.recallHistory,
                                    onClear: _controller.clearHistory,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // Compact phone / narrow window layout.
                final useFrame = constraints.maxWidth > 500;
                final content = _buildShell(
                  palette: palette,
                  showHistoryButton: true,
                  elevated: useFrame,
                );

                if (useFrame) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 440,
                          maxHeight: 780,
                        ),
                        child: content,
                      ),
                    ),
                  );
                }
                return content;
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShell({
    required CalculatorPalette palette,
    required bool showHistoryButton,
    required bool elevated,
  }) {
    final lastExpr = _controller.history.isNotEmpty
        ? _controller.history.first.expression
        : null;

    return Container(
      decoration: elevated
          ? BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: palette.surfaceBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: widget.isDarkMode ? 0.35 : 0.08,
                  ),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            )
          : BoxDecoration(color: palette.surface),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          _buildTopBar(palette: palette, showHistoryButton: showHistoryButton),
          const SizedBox(height: 10),
          Expanded(
            flex: _controller.isScientific ? 28 : 34,
            child: CalculatorDisplay(
              expression: _controller.formattedExpression,
              preview: _controller.preview,
              errorMessage: _controller.errorMessage,
              isScientific: _controller.isScientific,
              useDegrees: _controller.useDegrees,
              justEvaluated: _controller.justEvaluated,
              lastExpression: lastExpr,
            ),
          ),
          const SizedBox(height: 12),
          if (_controller.isScientific) ...[
            Expanded(flex: 24, child: _buildScientificPad()),
            const SizedBox(height: 8),
          ],
          Expanded(flex: _controller.isScientific ? 50 : 66, child: _buildMainPad()),
        ],
      ),
    );
  }

  Widget _buildTopBar({
    required CalculatorPalette palette,
    required bool showHistoryButton,
  }) {
    return Row(
      children: [
        _ToolbarChip(
          key: const Key('toggle_scientific'),
          label: _controller.isScientific ? 'SCI' : 'BASIC',
          icon: Icons.functions_rounded,
          active: _controller.isScientific,
          onPressed: _controller.toggleScientific,
        ),
        const Spacer(),
        IconButton(
          key: const Key('copy_button'),
          tooltip: 'Copy value',
          onPressed: _copyCurrentValue,
          icon: Icon(
            Icons.content_copy_rounded,
            size: 19,
            color: palette.textSecondary,
          ),
        ),
        if (showHistoryButton)
          IconButton(
            key: const Key('history_button'),
            tooltip: 'History',
            onPressed: _openHistorySheet,
            icon: Icon(
              Icons.history_rounded,
              size: 21,
              color: palette.textSecondary,
            ),
          ),
        IconButton(
          key: const Key('toggle_theme'),
          tooltip: widget.isDarkMode
              ? 'Switch to light mode'
              : 'Switch to dark mode',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            widget.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            size: 20,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildScientificPad() {
    const gap = 8.0;
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _sciKey('sin', () => _controller.inputFunction('sin')),
              const SizedBox(width: gap),
              _sciKey('cos', () => _controller.inputFunction('cos')),
              const SizedBox(width: gap),
              _sciKey('tan', () => _controller.inputFunction('tan')),
              const SizedBox(width: gap),
              _sciKey('ln', () => _controller.inputFunction('ln')),
              const SizedBox(width: gap),
              _sciKey('log', () => _controller.inputFunction('log')),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _sciKey('√', () => _controller.inputFunction('√'),
                  semanticLabel: 'Square root'),
              const SizedBox(width: gap),
              _sciKey('x²', _controller.inputSquare, semanticLabel: 'Square'),
              const SizedBox(width: gap),
              _sciKey('xʸ', () => _controller.inputOperator('^'),
                  semanticLabel: 'Power'),
              const SizedBox(width: gap),
              _sciKey('π', () => _controller.inputConstant('π'),
                  semanticLabel: 'Pi'),
              const SizedBox(width: gap),
              _sciKey('e', () => _controller.inputConstant('e'),
                  semanticLabel: 'Euler number'),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _sciKey('(', _controller.inputOpenParen,
                  semanticLabel: 'Open parenthesis'),
              const SizedBox(width: gap),
              _sciKey(')', _controller.inputCloseParen,
                  semanticLabel: 'Close parenthesis'),
              const SizedBox(width: gap),
              _sciKey('n!', _controller.inputFactorial,
                  semanticLabel: 'Factorial'),
              const SizedBox(width: gap),
              _sciKey('1/x', _controller.inputReciprocal,
                  semanticLabel: 'Reciprocal'),
              const SizedBox(width: gap),
              _sciKey(
                _controller.useDegrees ? 'DEG' : 'RAD',
                _controller.toggleAngleMode,
                semanticLabel: 'Toggle degrees or radians',
                active: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sciKey(
    String label,
    VoidCallback onPressed, {
    String? semanticLabel,
    bool active = false,
  }) {
    return Expanded(
      child: CalculatorButton(
        label: label,
        onPressed: onPressed,
        variant: CalculatorButtonVariant.scientific,
        semanticLabel: semanticLabel,
        borderRadius: 14,
        compact: true,
        active: active,
      ),
    );
  }

  Widget _buildMainPad() {
    const gap = 10.0;
    final clearLabel = _controller.hasExpression ? 'C' : 'AC';
    final isSci = _controller.isScientific;
    final radius = isSci ? 16.0 : 20.0;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _key(
                clearLabel,
                _controller.clear,
                variant: CalculatorButtonVariant.action,
                semanticLabel: 'Clear all',
                borderRadius: radius,
              ),
              const SizedBox(width: gap),
              _key(
                '( )',
                _controller.inputSmartParenthesis,
                variant: CalculatorButtonVariant.action,
                semanticLabel: 'Parentheses',
                borderRadius: radius,
              ),
              const SizedBox(width: gap),
              _key(
                '%',
                _controller.inputPercent,
                variant: CalculatorButtonVariant.action,
                semanticLabel: 'Percent',
                borderRadius: radius,
              ),
              const SizedBox(width: gap),
              _key(
                '÷',
                () => _controller.inputOperator('÷'),
                variant: CalculatorButtonVariant.operator,
                semanticLabel: 'Divide',
                borderRadius: radius,
              ),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _key('7', () => _controller.inputDigit('7'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('8', () => _controller.inputDigit('8'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('9', () => _controller.inputDigit('9'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key(
                '×',
                () => _controller.inputOperator('×'),
                variant: CalculatorButtonVariant.operator,
                semanticLabel: 'Multiply',
                borderRadius: radius,
              ),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _key('4', () => _controller.inputDigit('4'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('5', () => _controller.inputDigit('5'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('6', () => _controller.inputDigit('6'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key(
                '−',
                () => _controller.inputOperator('−'),
                variant: CalculatorButtonVariant.operator,
                semanticLabel: 'Subtract',
                borderRadius: radius,
              ),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _key('1', () => _controller.inputDigit('1'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('2', () => _controller.inputDigit('2'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key('3', () => _controller.inputDigit('3'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key(
                '+',
                () => _controller.inputOperator('+'),
                variant: CalculatorButtonVariant.operator,
                semanticLabel: 'Add',
                borderRadius: radius,
              ),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _key(
                '±',
                _controller.toggleSign,
                variant: CalculatorButtonVariant.number,
                semanticLabel: 'Toggle sign',
                borderRadius: radius,
              ),
              const SizedBox(width: gap),
              _key('0', () => _controller.inputDigit('0'),
                  borderRadius: radius),
              const SizedBox(width: gap),
              _key(
                '.',
                _controller.inputDecimal,
                semanticLabel: 'Decimal point',
                borderRadius: radius,
              ),
              const SizedBox(width: gap),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: CalculatorButton(
                        label: '⌫',
                        icon: Icons.backspace_outlined,
                        semanticLabel: 'Backspace',
                        variant: CalculatorButtonVariant.action,
                        borderRadius: radius,
                        compact: true,
                        onPressed: _controller.backspace,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: CalculatorButton(
                        label: '=',
                        semanticLabel: 'Equals',
                        variant: CalculatorButtonVariant.equals,
                        borderRadius: radius,
                        onPressed: _controller.evaluate,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(
    String label,
    VoidCallback onPressed, {
    CalculatorButtonVariant variant = CalculatorButtonVariant.number,
    String? semanticLabel,
    double borderRadius = 20,
  }) {
    return Expanded(
      child: CalculatorButton(
        label: label,
        onPressed: onPressed,
        variant: variant,
        semanticLabel: semanticLabel,
        borderRadius: borderRadius,
      ),
    );
  }
}

class _ToolbarChip extends StatelessWidget {
  const _ToolbarChip({
    super.key,
    required this.label,
    required this.onPressed,
    required this.active,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final bool active;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorPalette.of(context);
    final bg = active ? palette.chipActive : palette.actionKey;
    final fg = active ? palette.chipActiveText : palette.textSecondary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
