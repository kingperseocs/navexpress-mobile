import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The web splash's vending machine, filled with water up to [level] (0–1).
class VendingMachine extends StatelessWidget {
  const VendingMachine({
    super.key,
    required this.level,
    required this.seconds,
    required this.height,
  });

  final double level;

  /// Clock of the waves and bubbles.
  final double seconds;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * 2 / 3, height),
      painter: _VendingMachinePainter(level, seconds),
    );
  }
}

class _VendingMachinePainter extends CustomPainter {
  const _VendingMachinePainter(this.level, this.seconds);

  final double level;
  final double seconds;

  // Drawn on the web SVG's 200 × 300 canvas.
  static const _window = Rect.fromLTWH(22, 26, 116, 196);
  static const _wavelength = 60.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);

    void box(double x, double y, double w, double h, double r, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = color,
      );
    }

    void outline(Rect rect, double r, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(r)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    const dark = Color(0xFF1F2937);
    // Legs and body.
    box(22, 282, 14, 12, 3, dark);
    box(164, 282, 14, 12, 3, dark);
    box(8, 8, 184, 278, 14, const Color(0xFFE53935));
    outline(const Rect.fromLTWH(8, 8, 184, 278), 14, const Color(0xFFB71C1C));

    // Window: products, shelves and the water in front of them.
    final glass = RRect.fromRectAndRadius(_window, const Radius.circular(6));
    canvas.drawRRect(glass, Paint()..color = const Color(0xFF1E293B));
    canvas.save();
    canvas.clipRRect(glass);
    for (final top in const [34.0, 82.0, 130.0, 178.0]) {
      for (final left in const [34.0, 62.0, 90.0, 118.0]) {
        box(left, top, 16, 34, 5, Colors.white.withValues(alpha: 0.1));
      }
    }
    for (final y in const [74.0, 122.0, 170.0]) {
      box(_window.left, y, _window.width, 3, 0, Colors.white.withValues(alpha: 0.18));
    }
    _paintWater(canvas);
    canvas.drawRect(
      _window,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0)],
          stops: const [0, 0.45],
        ).createShader(_window),
    );
    canvas.restore();
    outline(_window, 6, const Color(0xFF111827));

    // Side panel: screen, buttons and coin slot.
    box(148, 26, 34, 196, 5, const Color(0xFFC62828));
    box(153, 34, 24, 30, 3, const Color(0xFF0EA5E9));
    box(156, 38, 18, 4, 2, const Color(0xCCE0F2FE));
    for (final y in const [72.0, 82.0, 92.0]) {
      box(155, y, 8, 6, 1.5, dark);
      box(165, y, 8, 6, 1.5, dark);
    }
    box(156, 108, 18, 10, 2, dark);
    box(161, 112, 8, 2, 1, const Color(0xFF9CA3AF));

    // Delivery slot.
    box(40, 236, 98, 26, 4, const Color(0xFF111827));
    final push = TextPainter(
      text: const TextSpan(
        text: 'PUSH',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: Color(0xFFF9FAFB),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    push.paint(canvas, Offset(90 - push.width / 2, 249 - push.height / 2));
    push.dispose();
  }

  void _paintWater(Canvas canvas) {
    final surface = _window.top + _window.height * (1 - level);

    Path wave(double shift, double crest) {
      final path = Path()..moveTo(shift, surface + crest);
      for (var x = shift; x < _window.right; x += _wavelength) {
        path
          ..quadraticBezierTo(x + 15, surface + crest - 7, x + 30, surface + crest)
          ..quadraticBezierTo(x + 45, surface + crest + 7, x + 60, surface + crest);
      }
      return path
        ..lineTo(_window.right + _wavelength, _window.bottom + 20)
        ..lineTo(shift, _window.bottom + 20)
        ..close();
    }

    // Two waves in opposite directions.
    canvas.drawPath(
      wave(seconds / 3.4 % 1 * _wavelength - _wavelength, 6),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.55),
    );
    canvas.drawPath(
      wave(-(seconds / 2.2 % 1) * _wavelength, 9),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xD97DD3FC), Color(0xEB0284C7)],
        ).createShader(Rect.fromLTWH(_window.left, surface, _window.width, 240)),
    );

    const bubbles = [30.0, 55.0, 78.0, 101.0, 124.0];
    for (var i = 0; i < bubbles.length; i++) {
      final t = (seconds - i * 0.45) / (2 + i % 3 * 0.6);
      if (t < 0) continue;
      final p = t % 1;
      final opacity = p < 0.2 ? p / 0.2 * 0.9 : (1 - p) / 0.8 * 0.9;
      canvas.drawCircle(
        Offset(bubbles[i], surface + 20 + 160 * math.pow(1 - p, 1.4)),
        1.6 + i % 3,
        Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_VendingMachinePainter old) => old.level != level || old.seconds != seconds;
}
