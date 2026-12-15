import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/book/book_plan.dart';

Person _p(String id, String name, {String gender = 'MALE', DateTime? born, DateTime? died, int? gen}) => Person(
      id: id,
      displayName: name,
      firstName: name.split(' ').first,
      gender: gender,
      living: died == null,
      birthDate: born,
      deathDate: died,
      generation: gen,
    );

Memory _m(String id, List<String> about, {DateTime? on}) =>
    Memory(id: id, scope: 'PERSONAL', title: id, memoryDate: on, personIds: about, media: const [], canEdit: false);

void main() {
  final today = DateTime(2026, 12, 15);
  // Pa (passed) + Mama (living, 84) in generation 1; Segun (61) and Funmi (married in, no generation, 40)
  // in generation 2; Tolu (36) in generation 3.
  final g = FamilyGraphData(
    familyName: 'Ògúnlèyé',
    generations: 3,
    people: [
      _p('tolu', 'Tolu', born: DateTime(1990, 2, 14), gen: 3),
      _p('ma', 'Mama Abike', gender: 'FEMALE', born: DateTime(1942, 9, 15), gen: 1),
      _p('pa', 'Pa Adewale', born: DateTime(1938, 4, 2), died: DateTime(2009, 2, 3), gen: 1),
      _p('segun', 'Segun', born: DateTime(1965, 3, 1), gen: 2),
      _p('funmi', 'Funmi', gender: 'FEMALE', born: DateTime(1986, 1, 1)),
    ],
    relationships: [
      Relationship(id: 'r1', from: 'pa', to: 'ma', type: 'SPOUSE_OF'),
      Relationship(id: 'r2', from: 'pa', to: 'segun', type: 'PARENT_OF'),
      Relationship(id: 'r3', from: 'ma', to: 'segun', type: 'PARENT_OF'),
      Relationship(id: 'r4', from: 'segun', to: 'funmi', type: 'SPOUSE_OF'),
      Relationship(id: 'r5', from: 'segun', to: 'tolu', type: 'PARENT_OF'),
    ],
  );

  test('ancestors and elders: the passed, and living people aged 60+, oldest generation first', () {
    final plan = BookPlan.build(g, const [], const BookOptions(), today: today);
    expect(plan.chapters.map((c) => c.person.id), ['pa', 'ma', 'segun']);
    expect(plan.parts.map((p) => p.generation), [1, 2]);
    expect(plan.parts.first.title, 'First generation');
  });

  test('everyone: married-in spouses join their partner’s generation', () {
    final plan = BookPlan.build(g, const [], const BookOptions(scope: BookScope.everyone), today: today);
    expect(plan.parts.map((p) => p.chapters.map((c) => c.person.id).toList()).toList(), [
      ['pa', 'ma'],
      ['segun', 'funmi'],
      ['tolu'],
    ]);
  });

  test('memories go to each chosen person they are about; family-wide ones go to Our story', () {
    final plan = BookPlan.build(
      g,
      [
        _m('wedding', ['pa', 'ma'], on: DateTime(1960)),
        _m('undated', ['pa']),
        _m('retirement', ['pa'], on: DateTime(1998)),
        _m('tolu-only', ['tolu']), // Tolu has no chapter in this book
        _m('reunion', const []),
      ],
      const BookOptions(),
      today: today,
    );
    final pa = plan.chapters.firstWhere((c) => c.person.id == 'pa');
    expect(pa.memories.map((m) => m.id), ['wedding', 'retirement', 'undated']);
    expect(plan.chapters.firstWhere((c) => c.person.id == 'ma').memories.map((m) => m.id), ['wedding']);
    expect(plan.familyMemories.map((m) => m.id), ['reunion']);
    expect(plan.stats.memories, 5);
  });

  test('in loving memory and stats', () {
    final plan = BookPlan.build(g, const [], const BookOptions(), today: today);
    expect(plan.remembered.map((p) => p.id), ['pa']);
    expect(plan.stats.earliestYear, 1938);
    expect(plan.stats.people, 5);
  });

  test('parentage line and ordinals', () {
    expect(parentage(g, g.byId['segun']!), 'Son of Pa Adewale and Mama Abike');
    expect(parentage(g, g.byId['pa']!), isNull);
    expect([1, 3, 11, 12, 22].map(ordinal), ['First', 'Third', '11th', '12th', '22nd']);
  });

  test('map projection keeps every place inside the box, north up', () {
    final points = [(lat: 6.52, lng: 3.38), (lat: 7.38, lng: 3.95), (lat: 51.5, lng: -0.12)]; // Lagos, Ibadan, London
    final proj = PlaceProjection.fit(points, 400, 300, pad: 20);
    for (final p in points) {
      final q = proj.project(p.lat, p.lng);
      expect(q.x, inInclusiveRange(20 - 1e-9, 380 + 1e-9));
      expect(q.y, inInclusiveRange(20 - 1e-9, 280 + 1e-9));
    }
    expect(proj.project(51.5, -0.12).y, lessThan(proj.project(6.52, 3.38).y)); // London is above Lagos
    // A single place sits in the middle.
    final one = PlaceProjection.fit([(lat: 6.5, lng: 3.4)], 200, 100).project(6.5, 3.4);
    expect(one.x, closeTo(100, 1e-9));
    expect(one.y, closeTo(50, 1e-9));
  });
}
