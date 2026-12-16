import 'dart:math' as math;

import '../tree/tree_scope.dart' show connection;
import '../../data/models.dart';

/// Who gets a chapter of their own.
enum BookScope {
  /// Everyone who has passed, plus living elders (60 and over). The usual family book.
  ancestors('Ancestors and elders', 'Those who have passed, and living relatives aged 60+'),

  /// Every person on the tree.
  everyone('Everyone', 'A chapter for every person on the tree');

  const BookScope(this.label, this.explain);
  final String label;
  final String explain;
}

/// Who the book is for. The book is made on the phone from what the server lets its maker
/// see, so it can never hold more than they may read. The audience narrows it further:
/// a private memory goes in only if EVERY reader of the book is allowed to see it.
enum BookAudience {
  family('Entire family', 'Memories shared with the whole family; every branch of the tree'),
  nuclear('Nuclear family', 'One household: a person, their current husband or wife (or wives), their children'),
  extended('Extended family', 'Also their parents, brothers and sisters'),
  people('Specific people', 'The whole tree, with only the memories all of them may see'),
  connection('Connection', 'Two or more people and only the relatives that link them; only whole-family memories'),
  custom('Custom selection', 'Pick generations, a branch or people; only whole-family memories');

  const BookAudience(this.label, this.explain);
  final String label;
  final String explain;

  bool get hasAnchor => this == nuclear || this == extended;

  /// The API's audience value for the household kinds.
  String get api => name.toUpperCase();
}

/// What the person chose in the sheet.
class BookOptions {
  const BookOptions({
    this.audience = BookAudience.family,
    this.anchorPersonId,
    this.chosenPeople = const {},
    this.chosenGenerations = const {},
    this.branchOf,
    this.scope = BookScope.ancestors,
    this.hideLivingDates = true,
    this.includePhotos = true,
    this.a5 = false,
    this.dedication,
    this.compiledBy,
  });

  final BookAudience audience;

  /// NUCLEAR / EXTENDED: whose household (null = the maker's own profile).
  final String? anchorPersonId;

  /// PEOPLE: the readers. CUSTOM: people to include.
  final Set<String> chosenPeople;

  /// CUSTOM: whole generations to include.
  final Set<int> chosenGenerations;

  /// CUSTOM: a branch: this person, their descendants and the spouses who married in.
  final String? branchOf;

  final BookScope scope;

  /// Leave out birth dates and timelines of living relatives (a book gets passed around).
  final bool hideLivingDates;
  final bool includePhotos;

  /// A5 is booklet size (A4 folded in half); A4 otherwise.
  final bool a5;
  final String? dedication;
  final String? compiledBy;
}

/// One person's chapter: who, which part of the book, and the memories told about them.
class Chapter {
  Chapter(this.person, this.generation, this.memories);
  final Person person;
  final int generation;
  final List<Memory> memories;
}

/// A part of the book: one generation.
class BookPart {
  BookPart(this.generation, this.chapters);
  final int generation;
  final List<Chapter> chapters;

  String get title => '${ordinal(generation)} generation';
}

/// Everything decided before drawing: pure, so it is unit tested.
class BookPlan {
  BookPlan({
    required this.parts,
    required this.familyMemories,
    required this.remembered,
    required this.stats,
  });

  final List<BookPart> parts;

  /// Memories about the whole family, not about one person ("Our story").
  final List<Memory> familyMemories;

  /// People who have passed, by date of death (the "In loving memory" page).
  final List<Person> remembered;
  final BookStats stats;

  List<Chapter> get chapters => [for (final p in parts) ...p.chapters];

  /// Most memories printed in one chapter; the rest are counted ("and 3 more in the app").
  static const memoriesPerChapter = 4;

  /// Most family-wide memories in "Our story".
  static const familyMemoryLimit = 6;

  static BookPlan build(FamilyGraphData g, List<Memory> memories, BookOptions o, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final generationOf = generations(g);

    bool gets(Person p) => switch (o.scope) {
          BookScope.everyone => true,
          BookScope.ancestors => !p.living || ((ageOn(p, now) ?? 0) >= 60),
        };

    final chosen = g.people.where(gets).toList()..sort((a, b) => compareForBook(a, b, generationOf));
    final ids = {for (final p in chosen) p.id};

    // Each memory goes to every chosen person it is about. Undated last, otherwise oldest first.
    final byPerson = <String, List<Memory>>{};
    final family = <Memory>[];
    for (final m in [...memories]..sort(_memoryOrder)) {
      final about = m.personIds.where(ids.contains).toList();
      if (about.isEmpty) {
        if (m.personIds.isEmpty) family.add(m);
        continue;
      }
      for (final id in about) {
        (byPerson[id] ??= []).add(m);
      }
    }

    final parts = <BookPart>[];
    for (final p in chosen) {
      final gen = generationOf[p.id] ?? 1;
      if (parts.isEmpty || parts.last.generation != gen) parts.add(BookPart(gen, []));
      parts.last.chapters.add(Chapter(p, gen, byPerson[p.id] ?? const []));
    }

    final remembered = g.people.where((p) => !p.living).toList()
      ..sort((a, b) {
        final ad = a.deathDate, bd = b.deathDate;
        if (ad == null && bd == null) return a.displayName.compareTo(b.displayName);
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });

    final births = g.people.map((p) => p.birthDate?.year).whereType<int>();
    final places = <String>{
      for (final p in g.people) ...[p.hometown, p.placeOfBirth, p.residence].whereType<String>().map(_placeKey),
    }..remove('');

    return BookPlan(
      parts: parts,
      familyMemories: family.take(familyMemoryLimit).toList(),
      remembered: remembered,
      stats: BookStats(
        people: g.people.length,
        generations: g.generations,
        earliestYear: births.isEmpty ? null : births.reduce(math.min),
        places: places.length,
        memories: memories.length,
      ),
    );
  }

  /// Generation number for each person (1 = the oldest). Uses the server's value; married-in
  /// spouses without one take their partner's.
  static Map<String, int> generations(FamilyGraphData g) {
    final out = <String, int>{
      for (final p in g.people)
        if (p.generation != null) p.id: p.generation!,
    };
    for (final p in g.people) {
      if (out.containsKey(p.id)) continue;
      final partner = g.spousesOf(p.id).map((s) => out[s.id]).whereType<int>();
      final child = g.childrenOf(p.id).map((c) => out[c.id]).whereType<int>();
      out[p.id] = partner.isNotEmpty ? partner.first : (child.isNotEmpty ? math.max(1, child.reduce(math.min) - 1) : 1);
    }
    return out;
  }

  /// Oldest generation first; within it, by birth (unknown last), then name.
  static int compareForBook(Person a, Person b, Map<String, int> gen) {
    final byGen = (gen[a.id] ?? 1).compareTo(gen[b.id] ?? 1);
    if (byGen != 0) return byGen;
    final ab = a.birthDate, bb = b.birthDate;
    if (ab != null && bb != null && ab != bb) return ab.compareTo(bb);
    if (ab != null && bb == null) return -1;
    if (ab == null && bb != null) return 1;
    return a.displayName.compareTo(b.displayName);
  }

  static int _memoryOrder(Memory a, Memory b) {
    final ad = a.memoryDate, bd = b.memoryDate;
    if (ad == null && bd == null) return a.title.compareTo(b.title);
    if (ad == null) return 1;
    if (bd == null) return -1;
    return ad.compareTo(bd);
  }

  static String _placeKey(String s) => s.trim().toLowerCase();
}

class BookStats {
  const BookStats({
    required this.people,
    required this.generations,
    required this.earliestYear,
    required this.places,
    required this.memories,
  });
  final int people;
  final int generations;
  final int? earliestYear;
  final int places;
  final int memories;
}

// ============================================================================================
// Audience: who is in the book, and which memories may go in
// ============================================================================================

/// The people the book covers, or null for everyone on the tree.
/// [group] is the household from the server (NUCLEAR / EXTENDED), so the app and the API
/// can't disagree on who a household is.
Set<String>? bookPeople(FamilyGraphData g, BookOptions o, {Set<String> group = const {}}) {
  switch (o.audience) {
    case BookAudience.family:
    case BookAudience.people:
      return null;
    case BookAudience.nuclear:
    case BookAudience.extended:
      return group;
    case BookAudience.connection:
      return connection(g, o.chosenPeople.toList());
    case BookAudience.custom:
      final gens = BookPlan.generations(g);
      return {
        ...o.chosenPeople,
        for (final p in g.people)
          if (o.chosenGenerations.contains(gens[p.id])) p.id,
        if (o.branchOf != null) ...branch(g, o.branchOf!),
      };
  }
}

/// A branch: [head], everyone descended from them, and the husbands and wives who married in.
Set<String> branch(FamilyGraphData g, String head) {
  final out = <String>{};
  final todo = [head];
  while (todo.isNotEmpty) {
    final id = todo.removeLast();
    if (!out.add(id)) continue;
    out.addAll(g.spousesOf(id).map((s) => s.id));
    todo.addAll(g.childrenOf(id).map((c) => c.id));
  }
  return out;
}

/// May this memory go in a book for [readers]?
///  - readers null (whole family, or a custom book that may be passed to anyone):
///    only memories shared with the whole family.
///  - otherwise every reader must be in the memory's audience. [groups] holds the server's
///    members for each "AUDIENCE|anchor" the memories use.
bool memoryFitsReaders(Memory m, Set<String>? readers, Map<String, Set<String>> groups) {
  if (m.audience == 'FAMILY') return true;
  if (readers == null || readers.isEmpty) return false;
  final allowed = switch (m.audience) {
    'PEOPLE' => m.viewerPersonIds.toSet(),
    'NUCLEAR' || 'EXTENDED' => groups[groupKey(m.audience, m.audienceAnchorId)] ?? const <String>{},
    _ => const <String>{},
  };
  return allowed.containsAll(readers);
}

String groupKey(String audience, String? anchor) => '$audience|$anchor';

/// The readers a book is for (null = the whole family).
Set<String>? bookReaders(BookOptions o, {Set<String> group = const {}}) => switch (o.audience) {
      // A connection or custom book may be passed to anyone: whole-family memories only.
      BookAudience.family || BookAudience.custom || BookAudience.connection => null,
      BookAudience.nuclear || BookAudience.extended => group,
      BookAudience.people => o.chosenPeople,
    };

/// The tree cut down to [ids]: only those people and the links between them. The book is
/// then drawn exactly as before (tree page, chapters, "In loving memory", numbers).
FamilyGraphData onlyPeople(FamilyGraphData g, Set<String> ids) => FamilyGraphData(
      familyName: g.familyName,
      generations: g.generations,
      people: g.people.where((p) => ids.contains(p.id)).toList(),
      relationships: g.relationships.where((r) => ids.contains(r.from) && ids.contains(r.to)).toList(),
    );

/// Age today, or at death; null if the birth date is unknown.
int? ageOn(Person p, DateTime today) {
  final b = p.birthDate;
  if (b == null) return null;
  final end = p.deathDate ?? today;
  var age = end.year - b.year;
  if (end.month < b.month || (end.month == b.month && end.day < b.day)) age--;
  return age;
}

/// 1 → "First", 2 → "Second" ... 11 → "11th".
String ordinal(int n) {
  const words = ['First', 'Second', 'Third', 'Fourth', 'Fifth', 'Sixth', 'Seventh', 'Eighth', 'Ninth', 'Tenth'];
  if (n >= 1 && n <= words.length) return words[n - 1];
  final suffix = (n % 100 >= 11 && n % 100 <= 13)
      ? 'th'
      : switch (n % 10) { 1 => 'st', 2 => 'nd', 3 => 'rd', _ => 'th' };
  return '$n$suffix';
}

/// "Son of Adewale and Morenike Ògúnlèyè" style line, from the tree. An adopted child keeps
/// both families: "Daughter of Kemi and Rasheed; adopted by Femi and Ngozi".
String? parentage(FamilyGraphData g, Person p) {
  final parents = g.parentsOf(p.id);
  if (parents.isEmpty) return null;
  String names(Iterable<Person> ps) {
    final n = ps.map((x) => x.displayName).toList();
    return n.length == 1 ? n.first : '${n.take(n.length - 1).join(', ')} and ${n.last}';
  }

  List<Person> ofKind(String kind) => parents.where((x) => g.parentKindOf(x.id, p.id) == kind).toList();
  final birth = ofKind('BIRTH'), adoptive = ofKind('ADOPTIVE'), foster = ofKind('FOSTER');
  final word = switch (p.gender) { 'MALE' => 'Son', 'FEMALE' => 'Daughter', _ => 'Child' };
  final parts = <String>[];
  if (birth.isNotEmpty) parts.add('$word of ${names(birth)}');
  if (adoptive.isNotEmpty) {
    parts.add(parts.isEmpty ? 'Adopted ${word.toLowerCase()} of ${names(adoptive)}' : 'adopted by ${names(adoptive)}');
  }
  if (foster.isNotEmpty) parts.add('${parts.isEmpty ? 'Raised' : 'raised'} by ${names(foster)}');
  return parts.join('; ');
}

/// Places on the map page, projected onto a [width] × [height] box.
///
/// Equirectangular, with longitude squeezed by cos(mid-latitude) so shapes aren't stretched,
/// then scaled to fit with [pad] around it, keeping the aspect ratio. Good enough for a
/// family spread across Nigeria and a few cities abroad; no map tiles are needed in a PDF.
class PlaceProjection {
  PlaceProjection._(this._minX, this._maxY, this._scale, this._offX, this._offY, this._k);

  final double _minX, _maxY, _scale, _offX, _offY, _k;

  factory PlaceProjection.fit(List<({double lat, double lng})> points, double width, double height, {double pad = 24}) {
    if (points.isEmpty) return PlaceProjection._(0, 0, 1, width / 2, height / 2, 1);
    final lats = points.map((p) => p.lat);
    final midLat = (lats.reduce(math.min) + lats.reduce(math.max)) / 2;
    final k = math.cos(midLat * math.pi / 180).abs().clamp(0.2, 1.0);
    final xs = points.map((p) => p.lng * k).toList();
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final minY = lats.reduce(math.min), maxY = lats.reduce(math.max);
    // A single place (or very close ones) still gets a sensible frame: at least 2 degrees.
    final spanX = math.max(maxX - minX, 2.0), spanY = math.max(maxY - minY, 2.0);
    final scale = math.min((width - 2 * pad) / spanX, (height - 2 * pad) / spanY);
    final offX = (width - (maxX - minX) * scale) / 2;
    final offY = (height - (maxY - minY) * scale) / 2;
    return PlaceProjection._(minX, maxY, scale, offX, offY, k);
  }

  /// Position from the top-left of the box (y grows downwards).
  ({double x, double y}) project(double lat, double lng) =>
      (x: _offX + (lng * _k - _minX) * _scale, y: _offY + (_maxY - lat) * _scale);
}
