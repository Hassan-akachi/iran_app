import 'dart:collection';

import '../../data/models.dart';
import '../book/book_plan.dart';

/// Who is on the tree (on screen, on a printed poster, or in a family book).
///  - everyone:   the whole family
///  - nuclear:    one household: a person, their current husband(s) or wife (wives), their children
///  - extended:   also their parents, brothers and sisters
///  - connection: two or more people and only the relatives that link them
///  - custom:     chosen people, generations and a branch
enum ScopeKind { everyone, nuclear, extended, connection, custom }

/// Pure Dart (no widgets), so it is unit tested. The tree screen, the print sheet and the
/// family book all use it, so "Mama's household" means the same everywhere.
///
/// Households use the same rule as memory privacy on the server (AudienceRules): current
/// partners only (a divorce or separation takes the ex out), adoptive and foster links count.
class TreeScope {
  const TreeScope({
    this.kind = ScopeKind.everyone,
    this.anchor,
    this.people = const {},
    this.generations = const {},
    this.branchOf,
  });

  final ScopeKind kind;

  /// Nuclear / extended: whose household (null = my own profile).
  final String? anchor;

  /// Connection: the people to connect. Custom: people to include.
  final Set<String> people;

  /// Custom: whole generations (1 = the oldest).
  final Set<int> generations;

  /// Custom: a branch (this person, their descendants and the partners who married in).
  final String? branchOf;

  static const everyone = TreeScope();

  bool get isEveryone => kind == ScopeKind.everyone;

  TreeScope copyWith({
    ScopeKind? kind,
    String? Function()? anchor,
    Set<String>? people,
    Set<int>? generations,
    String? Function()? branchOf,
  }) =>
      TreeScope(
        kind: kind ?? this.kind,
        anchor: anchor != null ? anchor() : this.anchor,
        people: people ?? this.people,
        generations: generations ?? this.generations,
        branchOf: branchOf != null ? branchOf() : this.branchOf,
      );

  /// What is missing before this scope can be shown, or null when it is ready.
  ScopeProblem? problem({String? me}) => switch (kind) {
        ScopeKind.everyone => null,
        ScopeKind.nuclear || ScopeKind.extended => (anchor ?? me) == null ? ScopeProblem.noAnchor : null,
        ScopeKind.connection => people.length < 2 ? ScopeProblem.pickTwo : null,
        ScopeKind.custom =>
          people.isEmpty && generations.isEmpty && branchOf == null ? ScopeProblem.pickSomething : null,
      };

  /// The people on the tree, or null for everyone. Empty when the scope isn't ready.
  Set<String>? peopleIn(FamilyGraphData g, {String? me}) {
    if (problem(me: me) != null) return isEveryone ? null : const {};
    switch (kind) {
      case ScopeKind.everyone:
        return null;
      case ScopeKind.nuclear:
        return household(g, (anchor ?? me)!);
      case ScopeKind.extended:
        return household(g, (anchor ?? me)!, extended: true);
      case ScopeKind.connection:
        return connection(g, people.toList());
      case ScopeKind.custom:
        final gens = BookPlan.generations(g);
        return {
          ...people.where(g.byId.containsKey),
          for (final p in g.people)
            if (generations.contains(gens[p.id])) p.id,
          if (branchOf != null && g.byId.containsKey(branchOf)) ...branch(g, branchOf!),
        };
    }
  }

  /// The tree cut down to this scope (the same graph when it is everyone).
  FamilyGraphData apply(FamilyGraphData g, {String? me}) {
    final ids = peopleIn(g, me: me);
    return ids == null ? g : onlyPeople(g, ids);
  }
}

enum ScopeProblem { noAnchor, pickTwo, pickSomething }

/// Current partners: not divorced or separated (a widow still counts, as on the server).
Set<String> currentSpouses(FamilyGraphData g, String id) => {
      for (final s in g.spouses[id] ?? const <String>[])
        if (!(g.marriage(id, s)?.endedByChoice ?? false)) s,
    };

/// Children of my parents, minus me (half, step-through-a-parent and adopted siblings included).
Set<String> siblings(FamilyGraphData g, String id) => {
      for (final p in g.parents[id] ?? const <String>[]) ...?g.children[p],
    }..remove(id);

/// A household: [anchor], their current partners and their children; [extended] adds their
/// parents, brothers and sisters.
Set<String> household(FamilyGraphData g, String anchor, {bool extended = false}) {
  if (!g.byId.containsKey(anchor)) return const {};
  return {
    anchor,
    ...currentSpouses(g, anchor),
    ...?g.children[anchor],
    if (extended) ...?g.parents[anchor],
    if (extended) ...siblings(g, anchor),
  };
}

/// [ids] and the relatives on the shortest family path between the first person and each of
/// the others: for two cousins, their parents and the grandparent they share. Blood links
/// (parent, child) are tried before marriages, so a path goes through a common ancestor when
/// it can. People with no link at all are still shown, on their own.
Set<String> connection(FamilyGraphData g, List<String> ids) {
  final known = ids.where(g.byId.containsKey).toList();
  if (known.isEmpty) return const {};
  final from = known.first;

  // Breadth-first search from the first person: the first time we reach someone is by a
  // shortest path, and `back` remembers the step we came from.
  final back = <String, String?>{from: null};
  final queue = Queue<String>()..add(from);
  while (queue.isNotEmpty) {
    final id = queue.removeFirst();
    for (final next in [
      ...?g.parents[id],
      ...?g.children[id],
      ...?g.spouses[id],
    ]) {
      if (back.containsKey(next)) continue;
      back[next] = id;
      queue.add(next);
    }
  }

  final out = <String>{...known};
  for (final to in known.skip(1)) {
    if (!back.containsKey(to)) continue; // not linked: shown alone
    String? step = to;
    while (step != null) {
      out.add(step);
      step = back[step];
    }
  }
  return out;
}
