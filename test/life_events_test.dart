import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/person/life_events.dart';

Person _p(String id, String name, {String gender = 'MALE', DateTime? born, DateTime? died}) => Person(
      id: id,
      displayName: name,
      firstName: name.split(' ').first,
      gender: gender,
      living: died == null,
      birthDate: born,
      deathDate: died,
    );

void main() {
  // Pa (1938–2009) married Mama in 1960; son Segun 1965; grandson Tolu 1990; great-grandchild Ire 2018
  // (after Pa died, so not on Pa's timeline). Pa's own father died in 1970.
  final g = FamilyGraphData(
    familyName: 'Ògúnlèyé',
    generations: 5,
    people: [
      _p('gg', 'Baba Àgbà', died: DateTime(1970, 1, 5)),
      _p('pa', 'Pa Adewale', born: DateTime(1938, 4, 2), died: DateTime(2009, 2, 3)),
      _p('ma', 'Mama Abike', gender: 'FEMALE', born: DateTime(1942, 9, 15)),
      _p('segun', 'Segun', born: DateTime(1965, 3, 1)),
      _p('tolu', 'Tolu', born: DateTime(1990, 2, 14)),
      _p('ire', 'Ire', gender: 'FEMALE', born: DateTime(2018, 10, 10)),
    ],
    relationships: [
      Relationship(id: 'r0', from: 'gg', to: 'pa', type: 'PARENT_OF'),
      Relationship(id: 'r1', from: 'pa', to: 'ma', type: 'SPOUSE_OF', startDate: DateTime(1960, 12, 20)),
      Relationship(id: 'r2', from: 'pa', to: 'segun', type: 'PARENT_OF'),
      Relationship(id: 'r3', from: 'segun', to: 'tolu', type: 'PARENT_OF'),
      Relationship(id: 'r4', from: 'tolu', to: 'ire', type: 'PARENT_OF'),
    ],
  );
  final memories = [
    Memory(id: 'm1', scope: 'PERSONAL', title: 'Retirement party', memoryDate: DateTime(1998, 6, 1),
        personIds: const ['pa'], media: const [], canEdit: false),
    Memory(id: 'm2', scope: 'PERSONAL', title: 'His favourite song', personIds: const ['pa'], media: const [],
        canEdit: false),
  ];

  test('a life in order, with undated memories last', () {
    final e = buildLifeEvents(g, g.byId['pa']!, memories);
    expect(e.map((x) => x.title).toList(), [
      'Pa was born',
      'Married Mama Abike',
      'Son Segun was born',
      'Father Baba Àgbà passed away',
      'Grandson Tolu was born',
      'Retirement party',
      'Pa passed away',
      'His favourite song',
    ]);
    expect(e.last.date, isNull);
  });

  test('events after their death are left out', () {
    final e = buildLifeEvents(g, g.byId['pa']!, const []);
    expect(e.any((x) => x.title.contains('Ire')), isFalse);
  });

  test('age at an event', () {
    final pa = g.byId['pa']!;
    expect(ageAt(pa, DateTime(1960, 12, 20)), 22);
    expect(ageAt(pa, DateTime(1939, 4, 1)), 0);
    expect(ageAt(pa, DateTime(1930)), isNull);
  });
}
