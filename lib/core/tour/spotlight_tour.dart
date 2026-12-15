import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../../l10n/l10n.dart';

/// One stop on the tour: the widget to light up (found through its [GlobalKey]) and what to say.
class TourStep {
  const TourStep({
    required this.target,
    required this.title,
    required this.body,
    this.circle = false,
    this.padding = 8,
  });

  final GlobalKey target;
  final String title;
  final String body;

  /// Round hole (icon buttons) instead of a rounded rectangle.
  final bool circle;
  final double padding;
}

/// "Seen it" flags, kept on the device.
class TourMemory {
  static const treeTour = 'tour.tree.v1';

  static Future<bool> seen(String id) async => (await SharedPreferences.getInstance()).getBool(id) ?? false;

  static Future<void> markSeen(String id) async => (await SharedPreferences.getInstance()).setBool(id, true);

  /// "Replay the tour" in Settings: the tour plays again next time a family opens.
  static Future<void> reset(String id) async => (await SharedPreferences.getInstance()).remove(id);
}

/// A coach-mark tour: dims the screen, cuts a spotlight around one widget at a time and shows a
/// tooltip card next to it ("2 of 6", title, text, Skip / Back / Next). The spotlight glides from
/// one target to the next. Steps whose widget isn't on screen are skipped.
///
/// Keyboard (web/desktop): → or Enter next, ← back, Esc skip.
class SpotlightTour {
  SpotlightTour._();

  static OverlayEntry? _entry;

  static bool get isShowing => _entry != null;

  static void show(BuildContext context, List<TourStep> steps, {VoidCallback? onDone}) {
    if (_entry != null) return;
    final visible = steps.where((s) => s.target.currentContext != null).toList();
    if (visible.isEmpty) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    _entry = OverlayEntry(
      builder: (_) => _TourOverlay(
        steps: visible,
        onClose: () {
          _entry?.remove();
          _entry = null;
          onDone?.call();
        },
      ),
    );
    overlay.insert(_entry!);
  }
}

class _TourOverlay extends StatefulWidget {
  const _TourOverlay({required this.steps, required this.onClose});

  final List<TourStep> steps;
  final VoidCallback onClose;

  @override
  State<_TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<_TourOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _move =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  final _focus = FocusNode();
  int _index = 0;
  Rect _from = Rect.zero;
  Rect _to = Rect.zero;

  TourStep get _step => widget.steps[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final r = _rectOf(_step);
      setState(() => _from = _to = r ?? Rect.zero);
      _move.value = 1;
      _focus.requestFocus();
      _announce();
    });
  }

  @override
  void dispose() {
    _move.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// The target's rectangle on screen, grown by its padding.
  Rect? _rectOf(TourStep s) {
    final ctx = s.target.currentContext;
    final box = ctx?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    return (topLeft & box.size).inflate(s.padding);
  }

  void _go(int to) {
    if (to < 0) return;
    if (to >= widget.steps.length) {
      widget.onClose();
      return;
    }
    final next = _rectOf(widget.steps[to]);
    if (next == null) {
      // Gone from the screen (e.g. tab switched): skip it.
      _go(to > _index ? to + 1 : to - 1);
      return;
    }
    setState(() {
      _from = Rect.lerp(_from, _to, Curves.easeInOutCubic.transform(_move.value))!;
      _to = next;
      _index = to;
    });
    _move.forward(from: 0);
    _announce();
  }

  void _announce() {
    SemanticsService.announce(
      'Step ${_index + 1} of ${widget.steps.length}. ${_step.title}. ${_step.body}',
      Directionality.of(context),
    );
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space) {
      _go(_index + 1);
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      _go(_index - 1);
    } else if (k == LogicalKeyboardKey.escape) {
      widget.onClose();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final screen = MediaQuery.sizeOf(context);
    final last = _index == widget.steps.length - 1;

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: _move,
          builder: (context, _) {
            final hole = Rect.lerp(_from, _to, Curves.easeInOutCubic.transform(_move.value))!;
            final card = _cardPosition(hole, screen);
            return Stack(children: [
              // Dim layer with the hole. Taps on the dim area do nothing (no accidental skips);
              // a tap inside the hole moves on.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    if (hole.contains(d.globalPosition)) _go(_index + 1);
                  },
                  child: CustomPaint(painter: _HolePainter(hole, circle: _step.circle)),
                ),
              ),
              Positioned(
                left: card.left,
                top: card.top,
                width: card.width,
                child: _TipCard(
                  step: _step,
                  index: _index,
                  total: widget.steps.length,
                  last: last,
                  colour: scheme.surface,
                  onNext: () => _go(_index + 1),
                  onBack: _index == 0 ? null : () => _go(_index - 1),
                  onSkip: widget.onClose,
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }

  /// Below the spotlight if there's room, otherwise above; clamped inside the screen.
  Rect _cardPosition(Rect hole, Size screen) {
    const gap = 14.0, margin = 16.0, estHeight = 190.0;
    final width = math.min(340.0, screen.width - 2 * margin);
    final below = screen.height - hole.bottom;
    final above = hole.top;
    double top;
    if (below >= estHeight + gap || below >= above) {
      top = math.min(hole.bottom + gap, screen.height - estHeight - margin);
    } else {
      top = math.max(margin, hole.top - gap - estHeight);
    }
    // A target filling most of the screen (the tree itself): put the card in the middle of it.
    if (hole.height > screen.height * 0.6) top = hole.center.dy - estHeight / 2;
    final left = (hole.center.dx - width / 2).clamp(margin, math.max(margin, screen.width - width - margin)).toDouble(); // clamp returns num
    return Rect.fromLTWH(left, top, width, estHeight);
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.hole, {required this.circle});

  final Rect hole;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final cut = Path();
    if (circle) {
      cut.addOval(Rect.fromCircle(center: hole.center, radius: hole.longestSide / 2));
    } else {
      cut.addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(14)));
    }
    final dim = Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), cut);
    canvas.drawPath(dim, Paint()..color = Colors.black.withValues(alpha: 0.62));
    // A soft ochre ring so the spotlight reads as "look here".
    canvas.drawPath(
      cut,
      Paint()
        ..color = IranColors.ochre.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole || old.circle != circle;
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.step,
    required this.index,
    required this.total,
    required this.last,
    required this.colour,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  final TourStep step;
  final int index;
  final int total;
  final bool last;
  final Color colour;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colour,
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(context.l10n.tourCount(index + 1, total),
                style: const TextStyle(
                    fontSize: 12, letterSpacing: 0.8, fontWeight: FontWeight.w700, color: IranColors.ochreText)),
            const Spacer(),
            IconButton(
              tooltip: context.l10n.closeTour,
              visualDensity: VisualDensity.compact,
              onPressed: onSkip,
              icon: const Icon(Icons.close, size: 20),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(step.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(step.body, style: const TextStyle(height: 1.4)),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            // Progress dots.
            for (var i = 0; i < total; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 4),
                width: i == index ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == index ? IranColors.ochre : IranColors.muted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const Spacer(),
            if (onBack != null) TextButton(onPressed: onBack, child: Text(context.l10n.back)),
            const SizedBox(width: 4),
            FilledButton(onPressed: onNext, child: Text(last ? context.l10n.letsGo : context.l10n.next)),
            const SizedBox(width: 8),
          ]),
        ]),
      ),
    );
  }
}
