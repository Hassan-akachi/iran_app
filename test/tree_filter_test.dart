import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/tree/tree_filter.dart';

Person _p(String id, String name, {String gender = 'MALE', bool living = true, String? maiden, String? hometown}) =>
    Person(
      id: id,
      displayName: name,
      firstName: name.split(' ').first,
      lastName: name.split(' ').last,
      gender: gender,
      living: living,
      maidenName: maiden,
      hometown: hometown,
    );

void main() {
  // Grandpa + Grandma → Dad → Me → Kid; Uncle is Dad's brother.
  final g = FamilyGraphData(
    familyName: 'Ògúnlèyé',
    generations: 4,
    people: [
      _p('gp', 'Pa Àdìsá Ògúnlèyé', living: false, hometown: 'Abẹ́òkúta'),
      _p('gm', 'Mama Fọláṣadé Ògúnlèyé', gender: 'FEMALE', living: false, maiden: 'Àjàyí'),
      _p('dad', 'Kúnlé Ògúnlèyé'),
      _p('uncle', 'Túndé Ògúnlèyé'),
      _p('me', 'Tolú Ògúnlèyé', gender: 'FEMALE'),
      _p('kid', 'Dàmílọ́lá Ògúnlèyé', gender: 'FEMALE'),
    ],
    relationships: [
      Relationship(id: 'r1', from: 'gp', to: 'gm', type: 'SPOUSE_OF'),
      Relationship(id: 'r2', from: 'gp', to: 'dad', type: 'PARENT_OF'),
      Relationship(id: 'r3', from: 'gm', to: 'dad', type: 'PARENT_OF'),
      Relationship(id: 'r4', from: 'gp', to: 'uncle', type: 'PARENT_OF'),
      Relationship(id: 'r5', from: 'dad', to: 'me', type: 'PARENT_OF'),
      Relationship(id: 'r6', from: 'me', to: 'kid', type: 'PARENT_OF'),
    ],
  );
  const rows = {'gp': 1, 'gm': 1, 'dad': 2, 'uncle': 2, 'me': 3, 'kid': 4};
  Set<String>? run(TreeFilter f) => f.apply(g, generationOf: (id) => rows[id]!, me: 'me');

  test('no filter means everyone shows normally', () {
    expect(run(TreeFilter.none), isNull);
    expect(run(const TreeFilter(query: '  ')), isNull);
  });

  test('search ignores tone marks and case', () {
    expect(run(const TreeFilter(query: 'tunde')), {'uncle'});
    expect(run(const TreeFilter(query: 'DAMILOLA')), {'kid'});
    expect(TreeFilter.normalize('Abẹ́òkúta'), 'abeokuta');
  });

  test('every word must match, across fields', () {
    expect(run(const TreeFilter(query: 'adisa abeokuta')), {'gp'});
    expect(run(const TreeFilter(query: 'adisa lagos')), isEmpty);
  });

  test('maiden name and hometown are searchable, with a hint', () {
    expect(run(const TreeFilter(query: 'ajayi')), {'gm'});
    expect(TreeFilter.matchedDetail(g.byId['gm']!, 'ajayi'), 'Née Àjàyí');
    expect(TreeFilter.matchedDetail(g.byId['gp']!, 'abeokuta'), 'Hometown: Abẹ́òkúta');
    expect(TreeFilter.matchedDetail(g.byId['gp']!, 'adisa'), isNull);
  });

  test('chips combine', () {
    expect(run(const TreeFilter(status: LifeStatus.deceased)), {'gp', 'gm'});
    expect(run(const TreeFilter(gender: GenderFilter.female, status: LifeStatus.living)), {'me', 'kid'});
    expect(run(const TreeFilter(generation: 2)), {'dad', 'uncle'});
    expect(const TreeFilter(generation: 2, gender: GenderFilter.male).chipCount, 2);
  });

  test('my direct line skips uncles and aunts', () {
    expect(run(const TreeFilter(myLineOnly: true)), {'gp', 'gm', 'dad', 'me', 'kid'});
    expect(run(const TreeFilter(myLineOnly: true, query: 'ogunleye', generation: 2)), {'dad'});
  });

  test('copyWith can clear the generation', () {
    const f = TreeFilter(generation: 3);
    expect(f.copyWith(generation: () => null).generation, isNull);
    expect(f.copyWith(query: 'x').generation, 3);
  });
}
