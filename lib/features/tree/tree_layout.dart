import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import '../../data/models.dart';

/// One drawn line: a polyline, solid or dashed.
class TreeLine {
  const TreeLine(this.points, {this.dashed = false, this.order});

  final List<Offset> points;

  /// Marriages: ended in divorce or separation. Parent links: adoption or fostering.
  final bool dashed;

  /// Marriages only: 1 = 1st marriage, 2 = 2nd... of the partner with more marriages;
  /// 0 = both partners' only marriage. Null for parent → child lines.
  final int? order;
}

/// "1st marriage", "2nd marriage"... over a founder's wife or husband.
class MarriagePill {
  const MarriagePill(this.center, this.order, this.dashed);

  /// Middle of the pill.
  final Offset center;
  final int order;
  final bool dashed;
}

/// Works out where every person card goes on the canvas, and the lines between them.
///
/// The idea (a simplified "tidy tree"):
///  - A UNIT is a blood relative plus the people who married in (no parents on this tree).
///  - One partner: the couple side by side, their children centred under both.
///  - Several partners (a man with four wives, a woman who remarried): each partner gets a
///    SEGMENT with her own children under her, in marriage order: [Pa][1st wife][2nd wife]...
///    A partner's other spouse who also married in (a widow's second husband) sits right after
///    her, with their children under him.
///  - CROWN: a founder (no parents) with two or more partners sits ALONE on the top row, centred
///    over the whole family; his partners form the next row, each with her own children below.
///  - A unit's WIDTH is the larger of its cards and its children's units side by side.
/// Everything is measured bottom-up (width), then placed top-down (x), so subtrees never overlap.
///
/// Lines:
///  - Partners next to each other: a short line at avatar height. Not next to each other: a
///    "lane" that rises above the row and comes down on the partner, so lines never cross cards.
///  - A crown founder to his partners: nested lanes from the bottom of his card, each ending on
///    a "1st / 2nd marriage" pill over her card.
///  - Divorce or separation: dashed. Adoption or fostering: a dashed parent line.
class TreeLayout {
  static const cardWidth = 104.0;
  static const cardHeight = 108.0;
  static const avatarCenterY = 33.0; // from the card's top: 8 padding + half of the 50 px avatar
  static const siblingGap = 30.0; // between neighbouring family branches
  static const branchGap = 40.0; // between a man's (or woman's) partner branches that have children
  static const spouseGap = 16.0; // between partners
  static const rowGap = 124.0; // vertical space for the connector lines
  static const margin = 40.0;
  static const laneStep = 9.0; // vertical spacing between marriage lanes above a row
  static const pillHeight = 22.0;

  TreeLayout._(this.positions, this.size, this.marriages, this.connectors, this.raisedLinks, this.marriedIn,
      this.pills, this.founders);

  /// Top-left corner of each person's card.
  final Map<String, Offset> positions;
  final Size size;

  /// Lines between partners (dashed when divorced or separated), with their order for colour.
  final List<TreeLine> marriages;

  /// Birth parent → children connectors.
  final List<TreeLine> connectors;

  /// Adoptive and foster parent → children connectors (drawn dashed).
  final List<TreeLine> raisedLinks;

  /// People who joined by marriage (drawn with a different avatar colour).
  final Set<String> marriedIn;

  /// "1st marriage"... pills over a crown founder's partners.
  final List<MarriagePill> pills;

  /// The people at the top of each family (gold border).
  final Set<String> founders;

  Offset center(String id) => positions[id]! + const Offset(cardWidth / 2, cardHeight / 2);

  /// Colour key of a marriage: the order of the marriage for the partner with more marriages
  /// (1st, 2nd...), or 0 when it is the only marriage of both.
  static int marriageColorOrder(FamilyGraphData g, String a, String b) {
    final sa = g.spouses[a] ?? const <String>[], sb = g.spouses[b] ?? const <String>[];
    final hub = sa.length >= sb.length ? a : b;
    final hubSpouses = hub == a ? sa : sb;
    if (hubSpouses.length < 2) return 0;
    return hubSpouses.indexOf(hub == a ? b : a) + 1;
  }

  static TreeLayout compute(FamilyGraphData g) {
    // The API sends people ordered by birth date: use that order for siblings.
    final order = {for (var i = 0; i < g.people.length; i++) g.people[i].id: i};
    int byAge(String a, String b) => order[a]!.compareTo(order[b]!);

    bool hasParents(String id) => (g.parents[id] ?? const []).isNotEmpty;
    List<String> spousesOf(String id) => g.spouses[id] ?? const <String>[]; // in marriage order
    List<String> kidsOf(String id) => g.children[id] ?? const <String>[];
    final placed = <String>{};
    final marriedIn = <String>{};
    final crowns = <String, List<String>>{}; // founder → his own partners on the row below

    _Unit build(String id, int depth) {
      placed.add(id);

      // The chain of partners: id's spouses who married in, each followed by any of HER other
      // spouses who also married in (Iyabode → her second husband Ganiyu).
      final chain = <String>[];
      final direct = <String>[];
      for (final p in spousesOf(id)) {
        if (hasParents(p) || placed.contains(p)) continue;
        chain.add(p);
        direct.add(p);
        placed.add(p);
        for (final q in spousesOf(p)) {
          if (q == id || hasParents(q) || placed.contains(q)) continue;
          chain.add(q);
          placed.add(q);
        }
      }
      if (hasParents(id)) marriedIn.addAll(chain); // a founder's wives are founders too

      // Crown: a founder with two or more partners is drawn alone above them.
      final crown = !hasParents(id) && direct.length >= 2;
      final kidDepth = depth + (crown ? 2 : 1);

      List<_Unit> unitsFor(Iterable<String> ids) {
        final list = ids.where((k) => !placed.contains(k)).toSet().toList()..sort(byAge);
        final out = <_Unit>[];
        for (final k in list) {
          if (!placed.contains(k)) out.add(build(k, kidDepth));
        }
        return out;
      }

      // One partner, nobody else in the chain: the classic couple, children centred under both.
      if (chain.length <= 1) {
        final kids = unitsFor([for (final p in [id, ...chain]) ...kidsOf(p)]);
        return _Unit.couple(id, chain, kids, depth);
      }

      // Several partners: each one's children go under her. A child's segment is the chain
      // member who is their other parent (nearest to the end of the chain wins, so Ganiyu's son
      // sits under Ganiyu, not under Iyabode). Children of id alone stay under id.
      String segmentOf(String kid) {
        final ps = g.parents[kid] ?? const <String>[];
        for (final m in chain.reversed) {
          if (ps.contains(m)) return m;
        }
        return id;
      }

      final bySegment = <String, List<String>>{};
      for (final m in [id, ...chain]) {
        for (final k in kidsOf(m)) {
          if (!placed.contains(k)) (bySegment[segmentOf(k)] ??= []).add(k);
        }
      }
      final segments = <_Segment>[];
      for (final m in [id, ...chain]) {
        final kids = unitsFor(bySegment[m] ?? const []);
        if (crown && m == id) {
          // His children with no known mother: a segment with no card of its own.
          if (kids.isNotEmpty) segments.add(_Segment(m, kids, card: false));
          continue;
        }
        segments.add(_Segment(m, kids));
      }
      if (crown) crowns[id] = direct;
      return _Unit.multi(segments, depth, crownId: crown ? id : null);
    }

    // Roots: oldest ancestors (no parents, and not married to someone who has parents).
    final roots = <_Unit>[];
    final founders = <String>{};
    for (final p in g.people) {
      if (placed.contains(p.id)) continue;
      final rootCandidate = !hasParents(p.id) && !spousesOf(p.id).any(hasParents);
      if (rootCandidate) {
        roots.add(build(p.id, 0));
        if (kidsOf(p.id).isNotEmpty) founders.add(p.id);
      }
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
    double avatarY(String id) => positions[id]!.dy + avatarCenterY;

    // Cards per row, left to right, to tell whether two partners sit next to each other.
    final rows = <double, List<String>>{};
    for (final e in positions.entries) {
      (rows[e.value.dy] ??= []).add(e.key);
    }
    for (final r in rows.values) {
      r.sort((a, b) => positions[a]!.dx.compareTo(positions[b]!.dx));
    }
    bool adjacent(String a, String b) {
      final pa = positions[a]!, pb = positions[b]!;
      if (pa.dy != pb.dy) return false;
      final row = rows[pa.dy]!;
      return (row.indexOf(a) - row.indexOf(b)).abs() == 1;
    }

    // ---- Crown lanes: founder → each of his partners, nested so they never cross.
    final marriages = <TreeLine>[];
    final pills = <MarriagePill>[];
    final crownPairs = <String>{};
    crowns.forEach((founder, partners) {
      final cx = c(founder).dx;
      final bottom = positions[founder]!.dy + cardHeight;
      for (final side in [-1, 1]) {
        final onSide = partners
            .where((p) => positions.containsKey(p) && (side < 0 ? c(p).dx < cx : c(p).dx >= cx))
            .toList()
          ..sort((a, b) => (c(b).dx - cx).abs().compareTo((c(a).dx - cx).abs())); // farthest first
        for (var k = 0; k < onSide.length; k++) {
          final p = onSide[k];
          final startX = cx + side * math.max(4.0, 44.0 - 14.0 * k);
          final laneY = bottom + 14 + 12.0 * k;
          final pillTop = positions[p]!.dy - pillHeight - 6;
          final dashed = g.marriage(founder, p)?.endedByChoice ?? false;
          final ord = marriageColorOrder(g, founder, p);
          marriages.add(TreeLine([
            Offset(startX, bottom),
            Offset(startX, laneY),
            Offset(c(p).dx, laneY),
            Offset(c(p).dx, pillTop),
          ], dashed: dashed, order: ord));
          pills.add(MarriagePill(Offset(c(p).dx, pillTop + pillHeight / 2), ord, dashed));
          crownPairs.add('$founder|$p');
        }
      }
    });

    // ---- Other partner lines
    final lanesUsed = <String, int>{}; // per person: lanes already leaving their card
    for (final r in g.relationships.where((r) => !r.isParent)) {
      if (!positions.containsKey(r.from) || !positions.containsKey(r.to)) continue;
      if (crownPairs.contains('${r.from}|${r.to}') || crownPairs.contains('${r.to}|${r.from}')) continue;
      final a = positions[r.from]!, b = positions[r.to]!;
      final dashed = r.endedByChoice;
      final ord = marriageColorOrder(g, r.from, r.to);
      if (adjacent(r.from, r.to)) {
        final (l, rt) = a.dx < b.dx ? (a, b) : (b, a);
        final y = l.dy + avatarCenterY;
        marriages.add(TreeLine([Offset(l.dx + cardWidth, y), Offset(rt.dx, y)], dashed: dashed, order: ord));
      } else if (a.dy == b.dy) {
        // A lane over the cards in between, leaving the partner with more spouses (the "hub").
        final hub = spousesOf(r.from).length >= spousesOf(r.to).length ? r.from : r.to;
        final other = hub == r.from ? r.to : r.from;
        final k = lanesUsed[hub] = (lanesUsed[hub] ?? -1) + 1;
        final top = a.dy;
        final laneY = top - 14 - laneStep * k;
        // Leave from the side of the card facing the partner, away from the centre where the
        // line from this person's own parents comes down. Higher lanes start nearer the centre,
        // so a lane's upright never crosses a lower lane.
        final dir = positions[other]!.dx > positions[hub]!.dx ? 1 : -1;
        final hubX = positions[hub]!.dx + cardWidth / 2 + dir * math.max(6.0, 36.0 - 8.0 * k);
        final otherX = c(other).dx;
        marriages.add(TreeLine(
          [Offset(hubX, top), Offset(hubX, laneY), Offset(otherX, laneY), Offset(otherX, top)],
          dashed: dashed,
          order: ord,
        ));
      } else {
        marriages.add(TreeLine([Offset(c(r.from).dx, avatarY(r.from)), Offset(c(r.to).dx, avatarY(r.to))],
            dashed: dashed, order: ord));
      }
    }

    // ---- Parent → children: one "bus" per set of parents, separately for birth and for
    // adoptive/foster links (dashed), so an adopted child shows both families.
    final groups = <String, List<String>>{};
    for (final p in g.people) {
      final byKind = <String, List<String>>{};
      for (final parent in g.parents[p.id] ?? const <String>[]) {
        final kind = g.parentKindOf(parent, p.id) == 'BIRTH' ? 'B' : g.parentKindOf(parent, p.id);
        (byKind[kind] ??= []).add(parent);
      }
      byKind.forEach((kind, ps) {
        ps.sort();
        (groups['$kind:${ps.join(',')}'] ??= []).add(p.id);
      });
    }
    final connectors = <TreeLine>[];
    final raisedLinks = <TreeLine>[];
    groups.forEach((key, kids) {
      final kind = key.substring(0, key.indexOf(':'));
      final dashed = kind != 'B';
      final out = dashed ? raisedLinks : connectors;
      final parentIds = key.substring(key.indexOf(':') + 1).split(',').where(positions.containsKey).toList();
      kids = kids.where(positions.containsKey).toList();
      if (parentIds.isEmpty || kids.isEmpty) return;
      final kidX = kids.map((k) => c(k).dx).reduce((a, b) => a + b) / kids.length;

      // Start: the middle of the line between two partners who sit side by side; otherwise the
      // bottom of the parent nearest the children (the lowest row first: a crown founder's
      // children come down from their mother, not from him).
      late Offset start;
      if (parentIds.length == 2 && adjacent(parentIds[0], parentIds[1])) {
        final pa = c(parentIds[0]), pb = c(parentIds[1]);
        start = Offset((pa.dx + pb.dx) / 2, avatarY(parentIds[0]));
      } else {
        final nearest = parentIds.reduce((a, b) {
          final ya = positions[a]!.dy, yb = positions[b]!.dy;
          if (ya != yb) return ya > yb ? a : b;
          return (c(a).dx - kidX).abs() <= (c(b).dx - kidX).abs() ? a : b;
        });
        start = Offset(c(nearest).dx, positions[nearest]!.dy + cardHeight);
      }
      final childTop = kids.map((k) => positions[k]!.dy).reduce(math.min);
      final busY = childTop - rowGap / 2 + (dashed ? 14 : 0);
      final xs = [...kids.map((k) => c(k).dx), start.dx];

      out.add(TreeLine([start, Offset(start.dx, busY)], dashed: dashed));
      out.add(TreeLine([Offset(xs.reduce(math.min), busY), Offset(xs.reduce(math.max), busY)], dashed: dashed));
      for (final k in kids) {
        out.add(TreeLine([Offset(c(k).dx, busY), Offset(c(k).dx, positions[k]!.dy)], dashed: dashed));
      }
    });

    return TreeLayout._(positions, size, marriages, connectors, raisedLinks, marriedIn, pills, founders);
  }
}

/// A partner in a multi-partner unit, with the children placed under her.
class _Segment {
  _Segment(this.id, this.kids, {this.card = true}) {
    kidsWidth = kids.isEmpty
        ? 0
        : kids.map((k) => k.width).reduce((a, b) => a + b) + TreeLayout.siblingGap * (kids.length - 1);
    width = math.max(card ? TreeLayout.cardWidth : 0, kidsWidth);
  }

  final String id;
  final List<_Unit> kids;

  /// False for a crown founder's own children: they hang under him, not under a partner card.
  final bool card;
  late final double kidsWidth;
  late final double width;
}

class _Unit {
  /// A person with at most one partner: cards side by side, children centred under both.
  _Unit.couple(String id, List<String> partners, List<_Unit> kids, this.depth)
      : segments = null,
        crownId = null,
        _cards = [id, ...partners],
        _kids = kids {
    final cards = _cards.length;
    final ownWidth = cards * TreeLayout.cardWidth + (cards - 1) * TreeLayout.spouseGap;
    final childrenWidth = kids.isEmpty
        ? 0.0
        : kids.map((k) => k.width).reduce((a, b) => a + b) + TreeLayout.siblingGap * (kids.length - 1);
    _ownWidth = ownWidth;
    _childrenWidth = childrenWidth;
    width = math.max(ownWidth, childrenWidth);
  }

  /// A person with several partners: one segment each, side by side. With [crownId], that
  /// person sits alone on the row above the segments.
  _Unit.multi(List<_Segment> this.segments, this.depth, {this.crownId})
      : _cards = const [],
        _kids = const [] {
    var w = 0.0;
    for (var i = 0; i < segments!.length; i++) {
      if (i > 0) w += _gap(segments![i - 1], segments![i]);
      w += segments![i].width;
    }
    width = math.max(w, TreeLayout.cardWidth);
    _ownWidth = w;
    _childrenWidth = w;
  }

  final int depth;
  final List<_Segment>? segments;
  final String? crownId;
  final List<String> _cards;
  final List<_Unit> _kids;
  late final double _ownWidth;
  late final double _childrenWidth;
  late final double width;

  /// Partners without children can sit close; branches with children need more room.
  static double _gap(_Segment a, _Segment b) =>
      a.kids.isEmpty && b.kids.isEmpty ? TreeLayout.spouseGap : TreeLayout.branchGap;

  static double rowY(int depth) => TreeLayout.margin + depth * (TreeLayout.cardHeight + TreeLayout.rowGap);

  void place(double left, Map<String, Offset> out) {
    final y = rowY(depth);
    final segs = segments;
    if (segs == null) {
      var x = left + (width - _ownWidth) / 2;
      for (final p in _cards) {
        out[p] = Offset(x, y);
        x += TreeLayout.cardWidth + TreeLayout.spouseGap;
      }
      x = left + (width - _childrenWidth) / 2;
      for (final k in _kids) {
        k.place(x, out);
        x += k.width + TreeLayout.siblingGap;
      }
      return;
    }
    final crown = crownId;
    if (crown != null) out[crown] = Offset(left + (width - TreeLayout.cardWidth) / 2, y);
    final segY = crown != null ? rowY(depth + 1) : y;
    var x = left + (width - _ownWidth) / 2;
    for (var i = 0; i < segs.length; i++) {
      final s = segs[i];
      if (i > 0) x += _gap(segs[i - 1], s);
      if (s.card) out[s.id] = Offset(x + (s.width - TreeLayout.cardWidth) / 2, segY);
      var kx = x + (s.width - s.kidsWidth) / 2;
      for (final k in s.kids) {
        k.place(kx, out);
        kx += k.width + TreeLayout.siblingGap;
      }
      x += s.width;
    }
  }
}
