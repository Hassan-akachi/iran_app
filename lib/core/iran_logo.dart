import 'package:flutter/material.dart';

import 'theme.dart';

/// The Ìrókò roots mark (logo concept B): ancestors as roots, children as branches,
/// "you" as the ochre node in the middle. Drawn in code, so it is sharp at any size.
class IranLogo extends StatelessWidget {
  const IranLogo({super.key, this.size = 40, this.onDark});

  final double size;

  /// Light strokes for dark backgrounds. Null = follow the app's light/dark theme.
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _RootsPainter(onDark: dark)),
    );
  }
}

class _RootsPainter extends CustomPainter {
  _RootsPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120; // the mark is designed on a 120×120 grid
    Offset p(double x, double y) => Offset(x * s, y * s);
    final ink = onDark ? Colors.white : IranColors.indigo;
    final bg = onDark ? IranColors.indigo : Colors.white;

    final stroke = Paint()
      ..color = ink
      ..strokeWidth = 6 * s
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(p(60, 26), p(60, 96), stroke);
    canvas.drawLine(p(60, 46), p(34, 28), stroke);
    canvas.drawLine(p(60, 46), p(86, 28), stroke);
    canvas.drawLine(p(60, 78), p(38, 100), stroke);
    canvas.drawLine(p(60, 78), p(82, 100), stroke);

    final fill = Paint()..color = ink;
    for (final c in [p(34, 28), p(86, 28), p(60, 20), p(38, 100), p(82, 100)]) {
      canvas.drawCircle(c, 7 * s, fill);
    }
    canvas.drawCircle(p(60, 62), 13 * s, Paint()..color = bg);
    canvas.drawCircle(p(60, 62), 10 * s, Paint()..color = IranColors.ochre);
  }

  @override
  bool shouldRepaint(_RootsPainter old) => old.onDark != onDark;
}
