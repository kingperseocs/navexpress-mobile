import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/theme.dart';
import 'vending_machine.dart';

/// Covers [child] when the app opens, like the web POS after logging in: the
/// vending machine fills with water, then the background breaks into squares
/// that vanish from the top down and uncover the screen underneath.
///
/// The water stops at 85 % until [ready] completes.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child, this.ready});

  final Widget child;
  final Future<void>? ready;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  static const _minVisible = Duration(milliseconds: 1500);
  static const _fullPause = Duration(milliseconds: 250);
  static const _loadingCeiling = 0.85;

  late final Ticker _ticker;
  final _frame = ValueNotifier(const _SplashFrame());
  Duration _last = Duration.zero;
  Duration? _fullAt;
  bool _ready = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    // A failed start must not leave the splash up forever: the screen below
    // is the one that explains the error.
    (widget.ready ?? Future<void>.value())
        .catchError((Object _) {})
        .whenComplete(() => _ready = true);
  }

  void _onTick(Duration now) {
    final frames = (now - _last).inMicroseconds / Duration.microsecondsPerSecond * 60;
    _last = now;

    var level = _frame.value.level;
    var leaving = Duration.zero;
    if (level < 0.999) {
      final canFinish = _ready && now >= _minVisible;
      final target = canFinish ? 1.0 : _loadingCeiling;
      final speed = canFinish ? 0.12 : 0.035;
      // Eases towards the target at the same pace on any refresh rate.
      level += (target - level) * (1 - math.pow(1 - speed, frames)) + 0.0015 * frames;
      level = math.min(target, level);
      if (level >= 0.999) _fullAt = now;
    } else {
      final sinceFull = now - _fullAt! - _fullPause;
      if (sinceFull > Duration.zero) leaving = sinceFull;
    }

    if (leaving >= DissolvePainter.total) {
      _ticker.stop();
      setState(() => _done = true);
      return;
    }
    _frame.value = _SplashFrame(level: level, now: now, leaving: leaving);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The same Stack during and after, so the screen below keeps its state.
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_done, child: widget.child),
        if (!_done)
          AbsorbPointer(
            child: Semantics(
              label: 'Cargando',
              child: ValueListenableBuilder(
                valueListenable: _frame,
                builder: (context, frame, logo) => _SplashView(frame: frame, logo: logo!),
                child: Image.asset('assets/images/logo.png', width: 240),
              ),
            ),
          ),
      ],
    );
  }
}

@immutable
class _SplashFrame {
  const _SplashFrame({this.level = 0, this.now = Duration.zero, this.leaving = Duration.zero});

  final double level;
  final Duration now;

  /// Time since the dissolve began; zero while filling.
  final Duration leaving;
}

class _SplashView extends StatelessWidget {
  const _SplashView({required this.frame, required this.logo});

  final _SplashFrame frame;
  final Widget logo;

  @override
  Widget build(BuildContext context) {
    final out = (frame.leaving.inMilliseconds / 360).clamp(0.0, 1.0);
    final enter = Curves.easeOutBack.transform((frame.now.inMilliseconds / 550).clamp(0.0, 1.0));
    final machineHeight = math.min(330.0, MediaQuery.sizeOf(context).height * 0.45);

    return CustomPaint(
      painter: DissolvePainter(color: AppColors.navy, elapsed: frame.leaving),
      child: Opacity(
        opacity: 1 - out,
        child: Transform.scale(
          scale: 1 - 0.04 * out,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              logo,
              const SizedBox(height: 28),
              Opacity(
                opacity: enter.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - enter)),
                  child: VendingMachine(
                    level: frame.level,
                    seconds: frame.now.inMicroseconds / Duration.microsecondsPerSecond,
                    height: machineHeight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The background as squares that shrink and fade, row by row from the top.
class DissolvePainter extends CustomPainter {
  const DissolvePainter({required this.color, required this.elapsed});

  final Color color;
  final Duration elapsed;

  static const _sweepMs = 700;
  static const _jitterMs = 260;
  static const _cellMs = 380;
  static const _cell = 30.0;
  static const total = Duration(milliseconds: _sweepMs + _jitterMs + _cellMs);

  // A stable pseudo-random number in [0, 1) for each square.
  static double _noise(int i) {
    final x = math.sin(i * 12.9898 + 78.233) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (elapsed == Duration.zero) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }
    final cols = (size.width / _cell).ceil();
    final rows = (size.height / _cell).ceil();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final delay = r / math.max(rows - 1, 1) * _sweepMs + _noise(r * cols + c) * _jitterMs;
        final t = ((elapsed.inMilliseconds - delay) / _cellMs).clamp(0.0, 1.0);
        if (t >= 1) continue;
        final eased = Curves.easeIn.transform(t);
        // +1 so neighbouring squares never show a seam.
        final side = (_cell + 1) * (1 - 0.8 * eased);
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset((c + 0.5) * _cell, (r + 0.5) * _cell),
            width: side,
            height: side,
          ),
          paint..color = color.withValues(alpha: 1 - eased),
        );
      }
    }
  }

  @override
  bool shouldRepaint(DissolvePainter old) => old.elapsed != elapsed || old.color != color;
}
