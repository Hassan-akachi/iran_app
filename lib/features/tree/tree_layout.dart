import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import '../../data/models.dart';

/// Works out where every person card goes on the canvas, and the lines between them.
///
/// The idea (a simplified "tidy tree"):
///  - A UNIT is a blood relative plus any spouse who married in (no parents on this tree).
///    Couples are drawn side by side.
///  - A unit's WIDTH is the larger of its own cards and all its children's units side by side.
///  - Children are centred under their parents; each generation is one row.
/// Everything is measured bottom-up (width), then placed top-down (x), so subtrees never overlap.
class TreeLayout {
  static const cardWidth = 180.0;
  static const cardHeight = 76.0;
  static const siblingGap = 40.0; // between neighbouring family branches
  static const spouseGap = 24.0; // between partners
  static const rowGap = 120.0; // vertical space for the connector lines
  static const margin = 80.0;

  TreeLayout._(this.positions, this.size, this.marriages, this.connectors, this.marriedIn);

  /// Top-left corner of each person's card.
  final Map<String, Offset> positions;
  final Size size;

  /// Lines between partners.
  final List<(Offset, Offset)> marriages;

  /// Parent → children connectors: polylines (down, across, down).
  final List<List<Offset>> connectors;

  /// People who joined by marriage (drawn with a different avatar colour).
  final Set<String> marriedIn;

  Offset center(String id) => positions[id]! + const Offset(cardWidth / 2, cardHeight / 2);

  static TreeLayout compute(FamilyGraphData g) {
    // The API sends people ordered by birth date: use that order for siblings.
    final order = {for (var i = 0; i < g.people.length; i++) g.people[i].id: i};
    int byAge(String a, String b) => order[a]!.compareTo(order[b]!);

    bool hasParents(String id) => (g.parents[id] ?? const []).isNotEmpty;
    final placed = <String>{};
    final marriedIn = <String>{};

    _Unit build(String id, int depth) {
      placed.add(id);
      final partners = (g.spouses[id] ?? const <String>[])
          .where((s) => !hasParents(s) && !placed.contains(s))
          .toList();
      placed.addAll(partners);
      if (hasParents(id)) marriedIn.addAll(partners);

      final kidIds = <String>{
        for (final p in [id, ...partners]) ...(g.children[p] ?? const <String>[]),
      }.where((k) => !placed.contains(k)).toList()
        ..sort(byAge);

      final kids = <_Unit>[];
      for (final k in kidIds) {
        if (!placed.contains(k)) kids.add(build(k, depth + 1));
      }
      return _Unit(id, partners, kids, depth);
    }

    // Roots: oldest ancestors (no parents, and not married to someone who has parents).
    final roots = <_Unit>[];
    for (final p in g.people) {
      if (placed.contains(p.id)) continue;
      final rootCandidate = !hasParents(p.id) && !(g.spouses[p.id] ?? const <String>[]).any(hasParents);
      if (rootCandidate) roots.add(build(p.id, 0));
    }
    // Anyone left (e.g. not connected to the rest yet) becomes their own small tree.
    for (final p in g.people) {
      if (!placed.contains(p.id)) roots.add(build(p.id, 0));
    }

    final positions = <String, Offset>{};
    var left = margin;
    for (final r in roots) {
      r.place(left, positions);
      left += r.width + siblingGap * 2;
    }

    var maxX = 0.0, maxY = 0.0;
    for (final o in positions.values) {
      maxX = math.max(maxX, o.dx + cardWidth);
      maxY = math.max(maxY, o.dy + cardHeight);
    }
    final size = Size(maxX + margin, maxY + margin);

    Offset c(String id) => positions[id]! + const Offset(cardWidth / 2, cardHeight / 2);

    // Partner lines (each couple once).
    final marriages = <(Offset, Offset)>[];
    final seen = <String>{};
    for (final r in g.relationships.where((r) => !r.isParent)) {
      final key = ([r.from, r.to]..sort()).join();
      if (seen.add(key) && positions.containsKey(r.from) && positions.containsKey(r.to)) {
        marriages.add((c(r.from), c(r.to)));
      }
    }

    // Children grouped by their set of parents → one "bus" line per group.
    final groups = <String, List<String>>{};
    for (final p in g.people) {
      final ps = [...(g.parents[p.id] ?? const <String>[])]..sort();
      if (ps.isNotEmpty) (groups[ps.join(',')] ??= []).add(p.id);
    }
    final connectors = <List<Offset>>[];
    groups.forEach((key, kids) {
      final parentIds = key.split(',').where(positions.containsKey).toList();
      if (parentIds.isEmpty) return;
      final pc = parentIds.map(c).toList();
      final startX = pc.map((o) => o.dx).reduce((a, b) => a + b) / pc.length;
      final sameRowCouple = pc.length == 2 && pc[0].dy == pc[1].dy;
      // From the middle of the partner line, or from the bottom of a single parent's card.
      final startY = sameRowCouple ? pc[0].dy : pc[0].dy + cardHeight / 2;
      final childTop = kids.map((k) => positions[k]!.dy).reduce(math.min);
      final busY = childTop - rowGap / 2;
      final xs = [...kids.map((k) => c(k).dx), startX];

      connectors.add([Offset(startX, startY), Offset(startX, busY)]);
      connectors.add([Offset(xs.reduce(math.min), busY), Offset(xs.reduce(math.max), busY)]);
      for (final k in kids) {
        connectors.add([Offset(c(k).dx, busY), Offset(c(k).dx, positions[k]!.dy)]);
      }
    });

    return TreeLayout._(positions, size, marriages, connectors, marriedIn);
  }
}

class _Unit {
  _Unit(this.id, this.partners, this.kids, this.depth) {
    final cards = 1 + partners.length;
    ownWidth = cards * TreeLayout.cardWidth + partners.length * TreeLayout.spouseGap;
    childrenWidth = kids.isEmpty
        ? 0
        : kids.map((k) => k.width).reduce((a, b) => a + b) + TreeLayout.siblingGap * (kids.length - 1);
    width = math.max(ownWidth, childrenWidth);
  }

  final String id;
  final List<String> partners;
  final List<_Unit> kids;
  final int depth;
  late final double ownWidth;
  late final double childrenWidth;
  late final double width;

  void place(double left, Map<String, Offset> out) {
    final y = TreeLayout.margin + depth * (TreeLayout.cardHeight + TreeLayout.rowGap);
    var x = left + (width - ownWidth) / 2;
    for (final p in [id, ...partners]) {
      out[p] = Offset(x, y);
      x += TreeLayout.cardWidth + TreeLayout.spouseGap;
    }
    x = left + (width - childrenWidth) / 2;
    for (final k in kids) {
      k.place(x, out);
      x += k.width + TreeLayout.siblingGap;
    }
  }
}
