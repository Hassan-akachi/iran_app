import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'theme.dart';

/// The opening animation (about 2 seconds):
///   1. the trunk grows upward
///   2. roots (ancestors) spread down, branches (children) spread up
///   3. the family nodes pop in, one after another
///   4. the ochre "you" node lands in the middle with a little bounce, then pulses
///   5. "Ìran" and the tagline slide up and fade in
/// It keeps pulsing gently if the app is still loading (e.g. the server is waking up).
class AnimatedSplash extends StatefulWidget {
  const AnimatedSplash({super.key, this.onIntroFinished, this.waiting = false});

  /// Called once the intro (not the pulse) has finished.
  final VoidCallback? onIntroFinished;

  /// Still waiting for the server: after the intro, show a spinner, and after a few seconds
  /// say why (the free Render server sleeps and takes up to a minute to wake).
  final bool waiting;

  /// Pure, so it is unit tested: which words to show after [waited].
  static SplashWait waitStage(Duration waited) => waited >= const Duration(seconds: 20)
      ? SplashWait.long
      : waited >= const Duration(seconds: 6)
          ? SplashWait.waking
          : SplashWait.quiet;

  static const introDuration = Duration(milliseconds: 2100);

  @override
  State<AnimatedSplash> createState() => _AnimatedSplashState();
}

class _AnimatedSplashState extends State<AnimatedSplash> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: AnimatedSplash.introDuration);
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  int _seconds = 0; // since the splash appeared, counted by _tick
  bool _introDone = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _intro.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _introDone = true);
      widget.onIntroFinished?.call();
      _pulse.repeat(reverse: true);
    });
    // Re-check every second so the message changes while we wait.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = CurvedAnimation(parent: _intro, curve: const Interval(0.62, 1, curve: Curves.easeOutCubic));
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 140,
              child: AnimatedBuilder(
                animation: Listenable.merge([_intro, _pulse]),
                builder: (_, __) => CustomPaint(
                  painter: _GrowingRootsPainter(_intro.value, _pulse.value,
                      ink: Theme.of(context).colorScheme.primary, bg: Theme.of(context).scaffoldBackgroundColor),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: text,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(text),
                child: Column(children: [
                  Text('Ìran', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 44)),
                  const SizedBox(height: 4),
                  const Text('Lineage · memories · history',
                      style: TextStyle(color: IranColors.muted, letterSpacing: 0.5)),
                  if (widget.waiting && _introDone) ...[
                    const SizedBox(height: 28),
                    const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                    if (_message(context) case final m?) ...[
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(m, textAlign: TextAlign.center, style: const TextStyle(color: IranColors.muted, fontSize: 13)),
                      ),
                    ],
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum SplashWait { quiet, waking, long }

extension on _AnimatedSplashState {
  String? _message(BuildContext context) => switch (AnimatedSplash.waitStage(Duration(seconds: _seconds))) {
        SplashWait.quiet => null,
        SplashWait.waking => context.l10n.wakingServer,
        SplashWait.long => context.l10n.wakingServerLong,
      };
}

/// Draws the Ìrókò roots mark at a given progress t (0 → 1).
class _GrowingRootsPainter extends CustomPainter {
  _GrowingRootsPainter(this.t, this.pulse, {required this.ink, required this.bg});

  final double t;
  final double pulse;
  final Color ink;
  final Color bg;

  /// Progress of one stage that runs from [start] to [end] of the whole animation.
  double _stage(double start, double end, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120;
    Offset p(double x, double y) => Offset(x * s, y * s);
    Offset lerp(Offset a, Offset b, double k) => Offset.lerp(a, b, k)!;

    final inkPaint = Paint()
      ..color = ink
      ..strokeWidth = 6 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 1. Trunk grows up from the bottom root junction.
    final trunk = _stage(0.0, 0.30);
    if (trunk > 0) canvas.drawLine(p(60, 96), lerp(p(60, 96), p(60, 26), trunk), inkPaint);

    // 2. Roots spread down, branches spread up.
    final spread = _stage(0.22, 0.52);
    if (spread > 0) {
      for (final (from, to) in [
        (p(60, 78), p(38, 100)),
        (p(60, 78), p(82, 100)),
        (p(60, 46), p(34, 28)),
        (p(60, 46), p(86, 28)),
      ]) {
        canvas.drawLine(from, lerp(from, to, spread), inkPaint);
      }
    }

    // 3. Family nodes pop in one by one (elastic overshoot).
    final nodes = [p(38, 100), p(82, 100), p(34, 28), p(86, 28), p(60, 20)];
    final fill = Paint()..color = ink;
    for (var i = 0; i < nodes.length; i++) {
      final k = _stage(0.42 + i * 0.05, 0.62 + i * 0.05, Curves.elasticOut);
      if (k > 0) canvas.drawCircle(nodes[i], 7 * s * k, fill);
    }

    // 4. The ochre "you" node drops in, bounces, then breathes.
    final you = _stage(0.60, 0.85, Curves.bounceOut);
    if (you > 0) {
      final y = 62 - (1 - you) * 30;
      final breathe = 1 + 0.08 * math.sin(pulse * math.pi);
      canvas.drawCircle(p(60, y), 13 * s * breathe, Paint()..color = bg);
      canvas.drawCircle(p(60, y), 10 * s * breathe, Paint()..color = IranColors.ochre);
      // Soft halo while pulsing.
      if (t >= 1) {
        canvas.drawCircle(
          p(60, y),
          (14 + 8 * pulse) * s,
          Paint()
            ..color = IranColors.ochre.withValues(alpha: 0.25 * (1 - pulse))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * s,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GrowingRootsPainter old) => old.t != t || old.pulse != pulse || old.ink != ink;
}
