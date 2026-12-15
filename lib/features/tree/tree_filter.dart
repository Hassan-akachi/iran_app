import '../../data/models.dart';

enum LifeStatus { all, living, deceased }

enum GenderFilter { all, male, female }

/// What the user typed in the tree's search box plus the chips they picked.
/// Pure Dart (no widgets) so it can be unit tested.
class TreeFilter {
  const TreeFilter({
    this.query = '',
    this.status = LifeStatus.all,
    this.gender = GenderFilter.all,
    this.generation,
    this.myLineOnly = false,
  });

  final String query;
  final LifeStatus status;
  final GenderFilter gender;

  /// 1 = the oldest row on the tree. Null = every generation.
  final int? generation;

  /// Only my direct line: me, my ancestors and my descendants.
  final bool myLineOnly;

  static const none = TreeFilter();

  bool get hasQuery => normalize(query).isNotEmpty;

  /// How many chips are on (shown as a badge on the filter button).
  int get chipCount =>
      (status != LifeStatus.all ? 1 : 0) +
      (gender != GenderFilter.all ? 1 : 0) +
      (generation != null ? 1 : 0) +
      (myLineOnly ? 1 : 0);

  bool get isActive => hasQuery || chipCount > 0;

  TreeFilter copyWith({
    String? query,
    LifeStatus? status,
    GenderFilter? gender,
    int? Function()? generation,
    bool? myLineOnly,
  }) =>
      TreeFilter(
        query: query ?? this.query,
        status: status ?? this.status,
        gender: gender ?? this.gender,
        generation: generation != null ? generation() : this.generation,
        myLineOnly: myLineOnly ?? this.myLineOnly,
      );

  TreeFilter clearChips() => TreeFilter(query: query);

  /// Ids of the people who match, or null when nothing is filtered (everyone shows normally).
  /// [generationOf] gives each person's row on the tree; [me] is the viewer's own person id.
  Set<String>? apply(FamilyGraphData g, {required int Function(String id) generationOf, String? me}) {
    if (!isActive) return null;
    final line = myLineOnly && me != null ? directLine(g, me) : null;
    final tokens = normalize(query).split(' ').where((t) => t.isNotEmpty).toList();
    return {
      for (final p in g.people)
        if ((status == LifeStatus.all || (status == LifeStatus.living) == p.living) &&
            (gender == GenderFilter.all || p.gender == (gender == GenderFilter.male ? 'MALE' : 'FEMALE')) &&
            (generation == null || generationOf(p.id) == generation) &&
            (line == null || line.contains(p.id)) &&
            tokens.every((t) => searchText(p).contains(t)))
          p.id,
    };
  }

  /// Me plus everyone above me (parents, grandparents…) and below me (children, grandchildren…).
  static Set<String> directLine(FamilyGraphData g, String me) {
    final out = {me};
    void walk(String id, Map<String, List<String>> edges) {
      for (final next in edges[id] ?? const <String>[]) {
        if (out.add(next)) walk(next, edges);
      }
    }

    walk(me, g.parents);
    walk(me, g.children);
    return out;
  }

  /// Every searchable field in one lowercase, accent-free string.
  static String searchText(Person p) => normalize([
        p.displayName,
        p.firstName,
        p.middleName,
        p.lastName,
        p.maidenName,
        p.preferredName,
        p.hometown,
        p.placeOfBirth,
        p.occupation,
      ].whereType<String>().join(' '));

  /// Which non-name field matched, so a result can say "Hometown: Abẹ́òkúta". Null if a name matched.
  static String? matchedDetail(Person p, String query) {
    final tokens = normalize(query).split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return null;
    final maiden = p.maidenName;
    final otherNames = normalize([p.displayName, p.firstName, p.middleName, p.lastName, p.preferredName]
        .whereType<String>()
        .join(' '));
    if (tokens.every(otherNames.contains)) return null; // a plain name match needs no hint
    if (maiden != null && tokens.every((t) => otherNames.contains(t) || normalize(maiden).contains(t))) {
      return 'Née $maiden';
    }
    for (final (label, value) in [
      ('Hometown', p.hometown),
      ('Born in', p.placeOfBirth),
      ('Occupation', p.occupation),
    ]) {
      if (value != null && tokens.any(normalize(value).contains)) return '$label: $value';
    }
    return null;
  }

  /// Lowercase, Yorùbá tone marks and under-dots removed, punctuation turned into spaces,
  /// so "ogunleye" finds "Ògúnlèyé" and "abeokuta" finds "Abẹ́òkúta".
  static String normalize(String s) {
    final out = StringBuffer();
    for (final rune in s.toLowerCase().runes) {
      // Combining marks (tone accents, under-dot) are dropped.
      if ((rune >= 0x0300 && rune <= 0x036F)) continue;
      final ch = String.fromCharCode(rune);
      final base = _fold[ch] ?? ch;
      out.write(_plain.hasMatch(base) ? base : ' ');
    }
    return out.toString().replaceAll(RegExp(r' +'), ' ').trim();
  }

  static final _plain = RegExp(r'^[a-z0-9]$');

  static const _fold = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ā': 'a', 'ä': 'a', 'ã': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ē': 'e', 'ë': 'e', 'ẹ': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ī': 'i', 'ï': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'ō': 'o', 'ö': 'o', 'õ': 'o', 'ọ': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ū': 'u', 'ü': 'u',
    'ṣ': 's', 'ń': 'n', 'ǹ': 'n', 'ñ': 'n', 'ḿ': 'm', 'ç': 'c',
  };
}
