import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../l10n/l10n.dart';
import 'person_avatar.dart';
import 'tree_layout.dart';
import 'tree_style.dart';

/// One person on the canvas (TREE_REDESIGN.md, section 3): a 104 × 108 card with the avatar on
/// top, the name and the years under it, and a small cross after the years of anyone who has died.
///  - "Me": indigo border and a "You" badge.  - The founder: gold border and a gold avatar ring.
///  - Avatar: indigo for blood relatives, sand for those who married in, grey once passed.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    required this.isMe,
    required this.isSelected,
    required this.marriedIn,
    required this.onTap,
    this.dimmed = false,
    this.founder = false,
  });

  final Person person;
  final bool isMe;
  final bool isSelected;
  final bool marriedIn;
  final bool founder;
  final VoidCallback onTap;

  /// Faded out because a search or filter is on and this person doesn't match.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (border, width) = isSelected
        ? (TreeColors.gold, 2.5)
        : founder
            ? (TreeColors.gold, 2.0)
            : isMe
                ? (dark ? const Color(0xFF8E9BE0) : TreeColors.indigo, 2.0)
                : (dark ? TreeColors.cardBorderDark : TreeColors.cardBorder, 1.0);
    final (avatarBg, avatarFg) = !person.living
        ? (TreeColors.deceased, Colors.white)
        : marriedIn
            ? (TreeColors.marriedIn, TreeColors.marriedInText)
            : (TreeColors.indigo, Colors.white);
    final datesColor = dark ? TreeColors.datesDark : TreeColors.dates;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: dimmed ? 0.22 : 1,
      child: Semantics(
        button: true,
        label: '${person.displayName}, ${person.years}',
        child: Material(
          color: dark ? TreeColors.cardDark : TreeColors.card,
          borderRadius: BorderRadius.circular(16),
          elevation: isSelected ? 8 : 2,
          shadowColor: const Color(0x33281E0A),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              width: TreeLayout.cardWidth,
              height: TreeLayout.cardHeight,
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border, width: width),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Column(children: [
                    Container(
                      padding: EdgeInsets.all(founder ? 2 : 0),
                      decoration: founder ? const BoxDecoration(color: TreeColors.gold, shape: BoxShape.circle) : null,
                      child: PersonAvatar(
                        person: person,
                        radius: founder ? 23 : 25,
                        marriedIn: marriedIn,
                        background: avatarBg,
                        foreground: avatarFg,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      person.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Flexible(
                        child: Text(person.years,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10.5, color: datesColor)),
                      ),
                      if (!person.living) ...[
                        const SizedBox(width: 3),
                        PassedOnCross(color: datesColor),
                      ],
                    ]),
                  ]),
                  if (isMe)
                    PositionedDirectional(
                      top: -18,
                      end: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                        decoration: BoxDecoration(color: TreeColors.indigo, borderRadius: BorderRadius.circular(8)),
                        child: Text(context.l10n.youBadge,
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small cross shown after the years of someone who has died.
class PassedOnCross extends StatelessWidget {
  const PassedOnCross({super.key, required this.color, this.size = 9});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size(size * 0.78, size), painter: _CrossPainter(color)),
      );
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), p);
    canvas.drawLine(Offset(0, size.height / 3), Offset(size.width, size.height / 3), p);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
