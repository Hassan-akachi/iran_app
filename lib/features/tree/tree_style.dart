import 'package:flutter/material.dart';

/// The colours of the family tree redesign (TREE_REDESIGN.md), in one place so the screen,
/// the legend and the printed poster agree.
class TreeColors {
  TreeColors._();

  static const canvas = Color(0xFFF4F1EA);
  static const canvasDark = Color(0xFF1A1D26);
  static const card = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF252A36);
  static const cardBorder = Color(0xFFE6E0D3);
  static const cardBorderDark = Color(0xFF3A4152);
  static const indigo = Color(0xFF1F2A5C); // blood relatives, "me", the sidebar
  static const gold = Color(0xFFE2A33B); // the founder's border and ring, sidebar selection
  static const marriedIn = Color(0xFFE9D9B5);
  static const marriedInText = Color(0xFF5B4520);
  static const deceased = Color(0xFF8C877C);
  static const dates = Color(0xFF5D5A66);
  static const datesDark = Color(0xFFB9B5C2);
  static const connector = Color(0xFF8E7E68);
  static const raised = Color(0xFF4F5DB0); // adopted or fostered
  static const searchBorder = Color(0xFFE2DCCF);
  static const filterButton = Color(0xFFF1EDE4);
  static const sidebarText = Color(0xFFE8EAF6);
  static const tagline = Color(0xFFC8CCE8);

  /// An only marriage, then 1st, 2nd, 3rd, 4th (repeating after four).
  static const onlyMarriage = Color(0xFFB5762A);
  static const marriages = [Color(0xFF3B6FD8), Color(0xFF2E8F57), Color(0xFFC06A1B), Color(0xFF7C4DCC)];

  /// Colour of a marriage line by its order (0 = the only marriage of both partners).
  static Color marriage(int? order) =>
      order == null || order <= 0 ? onlyMarriage : marriages[(order - 1) % marriages.length];
}

/// "Ogunleye family" → "Ogunleye", so titles that add "family" don't read "Ogunleye family family".
String familyShortName(String name) {
  final cut = name.replaceFirst(RegExp(r'\s+(family|famille|عائلة)$', caseSensitive: false), '').trim();
  return cut.isEmpty ? name : cut;
}
