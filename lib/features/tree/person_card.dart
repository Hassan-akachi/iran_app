import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import 'person_avatar.dart';
import 'tree_layout.dart';

/// One person on the canvas, the same look as the design prototype.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    required this.isMe,
    required this.isSelected,
    required this.marriedIn,
    required this.onTap,
    this.dimmed = false,
  });

  final Person person;
  final bool isMe;
  final bool isSelected;
  final bool marriedIn;
  final VoidCallback onTap;

  /// Faded out because a search or filter is on and this person doesn't match.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final border = isSelected
        ? IranColors.ochreText
        : isMe
            ? IranColors.indigo
            : Theme.of(context).colorScheme.outlineVariant;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: dimmed ? 0.22 : 1,
      child: Semantics(
      button: true,
      label: '${person.displayName}, ${person.years}',
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        elevation: isSelected ? 6 : 1,
        shadowColor: Colors.black26,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: TreeLayout.cardWidth,
            height: TreeLayout.cardHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 2),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  children: [
                    PersonAvatar(person: person, marriedIn: marriedIn),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(person.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(person.years, style: const TextStyle(fontSize: 12, color: IranColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isMe)
                  Positioned(
                    top: -21,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                      decoration: BoxDecoration(color: IranColors.indigo, borderRadius: BorderRadius.circular(99)),
                      child: const Text('You',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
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
