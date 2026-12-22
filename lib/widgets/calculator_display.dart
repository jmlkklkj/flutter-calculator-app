import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/calculator_theme.dart';

/// Displays the active expression, live evaluation preview, error feedback,
/// and last-calculation indicator.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.preview,
    required this.errorMessage,
    required this.isScientific,
    required this.useDegrees,
    required this.justEvaluated,
    this.lastExpression,
  });

  final String expression;
  final String preview;
  final String? errorMessage;
  final bool isScientific;
  final bool useDegrees;
  final bool justEvaluated;
  final String? lastExpression;

  void _copyExpression(BuildContext context) {
    final textToCopy = preview.isNotEmpty
        ? preview.replaceAll(',', '')
        : expression.replaceAll(',', '').replaceAll('−', '-');
    if (textToCopy.isEmpty) return;

    Clipboard.setData(ClipboardData(text: textToCopy));
    HapticFeedback.lightImpact();

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Copied $textToCopy'),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        width: 220,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorPalette.of(context);
    final length = expression.length;
    final expressionFontSize = length > 20
        ? 30.0
        : length > 14
        ? 36.0
        : length > 10
        ? 42.0
        : 52.0;

    return GestureDetector(
      onLongPress: () => _copyExpression(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompactHeight = constraints.maxHeight < 130;
          final isUltraCompact = constraints.maxHeight < 96;
          final verticalPadding = isUltraCompact
              ? 6.0
              : isCompactHeight
              ? 8.0
              : 14.0;
          final previewHeight = isUltraCompact
              ? 18.0
              : isCompactHeight
              ? 22.0
              : 28.0;
          final gap = isUltraCompact ? 2.0 : (isCompactHeight ? 4.0 : 8.0);
          final adaptiveFontSize = isUltraCompact
              ? expressionFontSize.clamp(22.0, 28.0)
              : isCompactHeight
              ? expressionFontSize.clamp(24.0, 34.0)
              : expressionFontSize;

          return Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              verticalPadding,
              20,
              verticalPadding,
            ),
            decoration: BoxDecoration(
              color: palette.displaySurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.surfaceBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Top subtle status line (angle mode badge or last expression).
                if (!isUltraCompact &&
                    (!isCompactHeight || isScientific || justEvaluated))
                  Row(
                    children: [
                      if (isScientific)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.chipActive,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            useDegrees ? 'DEG' : 'RAD',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: palette.chipActiveText,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: justEvaluated && lastExpression != null
                            ? Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '$lastExpression =',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: isCompactHeight ? 12 : 14,
                                    color: palette.textMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                const Spacer(),
                // Main expression readout with smooth horizontal scrolling for long input.
                Flexible(
                  flex: 0,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 120),
                      style: TextStyle(
                        fontSize: adaptiveFontSize,
                        fontWeight: FontWeight.w400,
                        height: 1.06,
                        letterSpacing: -1.0,
                        color: errorMessage != null
                            ? palette.error
                            : palette.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      child: SelectableText(
                        expression,
                        key: const Key('calculator_expression'),
                        maxLines: 1,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: gap),
                // Live preview or validation error message.
                SizedBox(
                  height: previewHeight,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: errorMessage != null
                          ? Text(
                              errorMessage!,
                              key: ValueKey('err_$errorMessage'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isCompactHeight ? 13 : 15,
                                fontWeight: FontWeight.w500,
                                color: palette.error,
                              ),
                            )
                          : preview.isNotEmpty
                          ? Text(
                              '= $preview',
                              key: const Key('calculator_preview'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isCompactHeight ? 17 : 22,
                                fontWeight: FontWeight.w400,
                                color: palette.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('empty_preview'),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
