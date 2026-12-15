import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/iran_logo.dart';
import '../../core/theme.dart';
import '../../core/data_saver.dart';

/// A family's own logo or crest; the Ìran mark when it has none.
class FamilyLogo extends StatelessWidget {
  const FamilyLogo({super.key, this.url, this.size = 44, this.bytes});

  final String? url;

  /// A logo picked but not uploaded yet (preview before Save).
  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(color: IranColors.indigo, borderRadius: BorderRadius.circular(size * 0.25)),
      child: IranLogo(size: size * 0.76, onDark: true),
    );
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Container(width: size, height: size, color: Colors.white, child: Image.memory(bytes!, fit: BoxFit.contain)),
      );
    }
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Container(
        width: size,
        height: size,
        color: Colors.white,
        child: Image.network(DataSaver.image(url!, width: 160), fit: BoxFit.contain, errorBuilder: (_, __, ___) => fallback),
      ),
    );
  }
}
