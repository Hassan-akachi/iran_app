import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../core/data_saver.dart';

/// Profile photo when there is one, otherwise initials on a colour:
/// indigo = blood relative, sand = married in, grey = deceased.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.person, this.radius = 22, this.marriedIn = false, this.imageBytes});

  final Person person;
  final double radius;
  final bool marriedIn;

  /// A photo picked on the device but not uploaded yet (preview before Save).
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    final bg = !person.living
        ? IranColors.deceased
        : marriedIn
            ? IranColors.marriedIn
            : IranColors.indigo;
    final fg = marriedIn && person.living ? const Color(0xFF4A3208) : Colors.white;
    final initials = Text(person.initials,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: radius * 0.68));

    if (imageBytes != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        child: ClipOval(child: Image.memory(imageBytes!, width: radius * 2, height: radius * 2, fit: BoxFit.cover)),
      );
    }
    final url = person.profilePhotoUrl;
    if (url == null) return CircleAvatar(radius: radius, backgroundColor: bg, child: initials);

    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: ClipOval(
        child: Image.network(
          DataSaver.image(url, width: radius * 2),
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          // A broken link or no internet: fall back to initials instead of an error icon.
          errorBuilder: (_, __, ___) => Center(child: initials),
          // Black and white for relatives who have passed.
          color: person.living ? null : Colors.grey,
          colorBlendMode: person.living ? null : BlendMode.saturation,
        ),
      ),
    );
  }
}
