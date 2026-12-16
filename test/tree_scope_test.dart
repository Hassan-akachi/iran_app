import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/features/tree/tree_layout.dart';
import 'package:iran_app/features/tree/tree_scope.dart';

import 'complex_family_test.dart' show compound;

/// The compound family: Pa with three wives (Iyabode divorced him and married Ganiyu),
/// Femi ═ Ngozi with Dayo (birth) and Toyin (adopted).
void main() {
  final g = compound();

  test('the whole family is everyone, unchanged', () {
    expect(TreeScope.everyone.peopleIn(g), isNull);
    expect(identical(TreeScope.everyone.apply(g), g), isTrue);
  });

  test('a nuclear family: the person, current partners and children; a divorce takes the ex out', () {
    expect(household(g, 'femi'), {'femi', 'ngozi', 'dayo', 'toyin'}); // adopted Toyin counts
    expect(household(g, 'pa'), {'pa', 'abike', 'ajoke', 'segun', 'femi', 'bukola', 'deola', 'deji'});
    expect(household(g, 'pa').contains('iyabode'), isFalse);
    expect(household(g, 'iyabode'), {'iyabode', 'ganiyu', 'bukola', 'wasiu'});
  });

  test('an extended family adds parents, brothers and sisters', () {
    expect(household(g, 'femi', extended: true),
        {'femi', 'ngozi', 'dayo', 'toyin', 'pa', 'abike', 'segun', 'bukola', 'deola', 'deji'});
  });

  test('"my household" falls back to my own profile, and asks for one when I have none', () {
    const mine = TreeScope(kind: ScopeKind.nuclear);
    expect(mine.peopleIn(g, me: 'femi'), {'femi', 'ngozi', 'dayo', 'toyin'});
    expect(mine.problem(), ScopeProblem.noAnchor);
    expect(mine.peopleIn(g), isEmpty);
  });

  test('a connection shows only the people that link them', () {
    // Dayo and Wasiu: Dayo → Femi → Pa → (his ex-wife) Iyabode → Wasiu, the shortest path.
    final link = connection(g, ['dayo', 'wasiu']);
    expect(link.contains('dayo') && link.contains('wasiu'), isTrue);
    expect(link.contains('femi') && link.contains('pa'), isTrue);
    expect(link.length, 5);
    expect(link.contains('abike'), isFalse); // nothing else
    // Cousins through a shared grandparent, not a marriage.
    expect(connection(g, ['dayo', 'deji']), {'dayo', 'femi', 'pa', 'deji'});
    // Three people: one tree that links them all.
    expect(connection(g, ['dayo', 'deji', 'segun']), {'dayo', 'femi', 'pa', 'deji', 'segun'});
    expect(const TreeScope(kind: ScopeKind.connection, people: {'dayo'}).problem(), ScopeProblem.pickTwo);
  });

  test('a custom selection joins people, generations and a branch', () {
    final scope = TreeScope(kind: ScopeKind.custom, people: const {'ngozi'}, branchOf: 'iyabode');
    expect(scope.peopleIn(g), {'ngozi', 'iyabode', 'pa', 'ganiyu', 'bukola', 'wasiu'});
    expect(const TreeScope(kind: ScopeKind.custom).problem(), ScopeProblem.pickSomething);
  });

  test('a cut tree lays out on its own: Mama Iyabode\'s household as a poster', () {
    final cut = const TreeScope(kind: ScopeKind.nuclear, anchor: 'iyabode').apply(g);
    expect(cut.people.map((p) => p.id).toSet(), {'iyabode', 'ganiyu', 'bukola', 'wasiu'});
    expect(cut.relationships.every((r) => cut.byId.containsKey(r.from) && cut.byId.containsKey(r.to)), isTrue);
    final layout = TreeLayout.compute(cut);
    expect(layout.positions.keys.toSet(), cut.people.map((p) => p.id).toSet());
  });
}
