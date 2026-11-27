import 'dart:math' as math;

import 'package:flutter/widgets.dart';

// Design-library-free building blocks for the default offline UI.
//
// Everything here depends only on `package:flutter/widgets.dart`, so the
// package works with `material_ui`, `cupertino_ui`, the legacy
// `package:flutter/material.dart` or no design library at all.

/// The base text style for the offline screen and banners.
///
/// It replaces the ambient [DefaultTextStyle] so text never inherits the
/// debug "missing Material" style (red, double-underlined) when the checker
/// sits above any design-library widget, e.g. in `MaterialApp.builder`.
TextStyle offlineBaseTextStyle({required bool isDark}) {
  return TextStyle(
    color: isDark ? const Color(0xFFEDEDED) : const Color(0xFF2C2C2C),
    fontSize: 14,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
  );
}

/// A Wi-Fi glyph, optionally crossed out, drawn without an icon font.
class WifiStatusIcon extends StatelessWidget {
  /// Creates a Wi-Fi glyph. When [offline] is true the glyph is crossed out.
  const WifiStatusIcon({
    super.key,
    required this.offline,
    required this.color,
    required this.size,
  });

  /// Whether to draw the crossed-out (no connection) variant.
  final bool offline;

  /// The glyph color.
  final Color color;

  /// The width and height of the glyph.
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _WifiPainter(offline: offline, color: color),
      ),
    );
  }
}

class _WifiPainter extends CustomPainter {
  const _WifiPainter({required this.offline, required this.color});

  final bool offline;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.09
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height * 0.8);
    const sweep = math.pi / 2;
    const startAngle = -math.pi * 3 / 4;
    for (final radius in [s * 0.2, s * 0.38, s * 0.56]) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        stroke,
      );
    }
    canvas.drawCircle(
      center,
      s * 0.07,
      Paint()..color = color,
    );

    if (offline) {
      canvas.drawLine(
        Offset(size.width * 0.14, size.height * 0.1),
        Offset(size.width * 0.86, size.height * 0.9),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_WifiPainter oldDelegate) =>
      oldDelegate.offline != offline || oldDelegate.color != color;
}

/// A close (x) glyph drawn without an icon font.
class CloseIcon extends StatelessWidget {
  /// Creates a close glyph.
  const CloseIcon({super.key, required this.color, required this.size});

  /// The glyph color.
  final Color color;

  /// The width and height of the glyph.
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _ClosePainter(color),
      ),
    );
  }
}

class _ClosePainter extends CustomPainter {
  const _ClosePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.1
      ..strokeCap = StrokeCap.round;
    final a = size.width * 0.25;
    final b = size.width * 0.75;
    canvas.drawLine(Offset(a, a), Offset(b, b), paint);
    canvas.drawLine(Offset(b, a), Offset(a, b), paint);
  }

  @override
  bool shouldRepaint(_ClosePainter oldDelegate) => oldDelegate.color != color;
}

/// An indeterminate circular spinner.
class Spinner extends StatefulWidget {
  /// Creates a spinner.
  const Spinner({
    super.key,
    required this.color,
    this.size = 20,
    this.strokeWidth = 2,
  });

  /// The arc color.
  final Color color;

  /// The width and height of the spinner.
  final double size;

  /// The arc thickness.
  final double strokeWidth;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _ArcPainter(widget.color, widget.strokeWidth),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color, this.strokeWidth);

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 1.5,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// The default retry button: a rounded pill that supports tap, keyboard
/// activation, focus highlighting, hover cursor and screen readers.
class RetryButton extends StatefulWidget {
  /// Creates a retry button. A `null` [onPressed] disables it.
  const RetryButton({
    super.key,
    required this.onPressed,
    required this.isChecking,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  /// Called when the button is activated, or `null` to disable it.
  final VoidCallback? onPressed;

  /// Whether to show a spinner instead of [label].
  final bool isChecking;

  /// The button text.
  final String label;

  /// The fill color.
  final Color backgroundColor;

  /// The text and spinner color.
  final Color foregroundColor;

  @override
  State<RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<RetryButton> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final radius = BorderRadius.circular(30);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: () => _setPressed(false),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 100),
            opacity: _pressed ? 0.8 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                borderRadius: radius,
                border: _focused
                    ? Border.all(
                        color: widget.backgroundColor.withAlpha(128),
                        width: 3,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      )
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                child: widget.isChecking
                    ? Spinner(color: widget.foregroundColor)
                    : Text(
                        widget.label,
                        style: TextStyle(
                          color: widget.foregroundColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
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
