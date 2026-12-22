import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/calculator_theme.dart';

/// Visual category controlling a calculator key's fill, text color, and weight.
enum CalculatorButtonVariant {
  number,
  action,
  operator,
  scientific,
  equals,
}

/// Tactile calculator key with subtle spring-scale press feedback.
class CalculatorButton extends StatefulWidget {
  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CalculatorButtonVariant.number,
    this.icon,
    this.semanticLabel,
    this.fontSize,
    this.borderRadius = 20,
    this.compact = false,
    this.active = false,
  });

  final String label;
  final VoidCallback onPressed;
  final CalculatorButtonVariant variant;
  final IconData? icon;
  final String? semanticLabel;
  final double? fontSize;
  final double borderRadius;
  final bool compact;
  final bool active;

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _pressed = false;

  void _handlePress() {
    HapticFeedback.selectionClick();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorPalette.of(context);

    final (background, foreground, fontWeight) = switch (widget.variant) {
      CalculatorButtonVariant.number => (
        palette.numberKey,
        palette.numberKeyText,
        FontWeight.w500,
      ),
      CalculatorButtonVariant.action => (
        palette.actionKey,
        palette.actionKeyText,
        FontWeight.w600,
      ),
      CalculatorButtonVariant.operator => (
        palette.operatorKey,
        palette.operatorKeyText,
        FontWeight.w500,
      ),
      CalculatorButtonVariant.scientific => (
        widget.active ? palette.chipActive : palette.scientificKey,
        widget.active ? palette.chipActiveText : palette.scientificKeyText,
        FontWeight.w500,
      ),
      CalculatorButtonVariant.equals => (
        palette.equalsKey,
        palette.equalsKeyText,
        FontWeight.w600,
      ),
    };

    final effectiveFontSize =
        widget.fontSize ??
        switch (widget.variant) {
          CalculatorButtonVariant.operator => 26.0,
          CalculatorButtonVariant.equals => 28.0,
          CalculatorButtonVariant.scientific => 15.0,
          CalculatorButtonVariant.action => 20.0,
          CalculatorButtonVariant.number => 24.0,
        };

    final radius = BorderRadius.circular(widget.borderRadius);

    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOutCubic,
        child: Material(
          color: background,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            splashColor: foreground.withValues(alpha: 0.12),
            highlightColor: foreground.withValues(alpha: 0.08),
            onHighlightChanged: (value) {
              if (_pressed != value) {
                setState(() => _pressed = value);
              }
            },
            onTap: _handlePress,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 4 : 8,
                  vertical: widget.compact ? 4 : 6,
                ),
                child: widget.icon != null
                    ? Icon(
                        widget.icon,
                        size: widget.compact ? 18 : 22,
                        color: foreground,
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: effectiveFontSize,
                            fontWeight: fontWeight,
                            color: foreground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            letterSpacing:
                                widget.variant ==
                                    CalculatorButtonVariant.scientific
                                ? 0.2
                                : -0.3,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
