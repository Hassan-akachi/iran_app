import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/tree/tree_layout.dart';

/// The demo Ogunleye family, as the API would return it (people ordered by birth date).
FamilyGraphData ogunleye() {
  Person p(String id, int born) =>
      Person(id: id, displayName: id, firstName: id, gender: 'UNKNOWN', birthDate: DateTime(born));
  final people = [
    p('adewale', 1928), p('abike', 1933), p('segun', 1955), p('kunle', 1957), p('funmi', 1958),
    p('bisi', 1960), p('tunde', 1963), p('tolu', 1984), p('yetunde', 1986), p('dami', 1988),
    p('ayo', 1990), p('taiwo', 1993), p('kehinde', 1993), p('ire', 2015), p('dara', 2019),
  ];
  var n = 0;
  Relationship rel(String from, String to, String type) =>
      Relationship(id: '${n++}', from: from, to: to, type: type);
  final rels = <Relationship>[
    rel('adewale', 'abike', 'SPOUSE_OF'),
    rel('segun', 'funmi', 'SPOUSE_OF'),
    rel('kunle', 'bisi', 'SPOUSE_OF'),
    rel('tolu', 'yetunde', 'SPOUSE_OF'),
    for (final c in ['segun', 'bisi', 'tunde']) ...[rel('adewale', c, 'PARENT_OF'), rel('abike', c, 'PARENT_OF')],
    for (final c in ['tolu', 'dami']) ...[rel('segun', c, 'PARENT_OF'), rel('funmi', c, 'PARENT_OF')],
    for (final c in ['ayo', 'taiwo', 'kehinde']) ...[rel('bisi', c, 'PARENT_OF'), rel('kunle', c, 'PARENT_OF')],
    for (final c in ['ire', 'dara']) ...[rel('tolu', c, 'PARENT_OF'), rel('yetunde', c, 'PARENT_OF')],
  ];
  return FamilyGraphData(familyName: 'Ogunleye', generations: 4, people: people, relationships: rels);
}

void main() {
  final layout = TreeLayout.compute(ogunleye());
  double y(String id) => layout.positions[id]!.dy;
  double x(String id) => layout.positions[id]!.dx;

  test('everyone gets a position', () {
    expect(layout.positions.length, 15);
  });

  test('each generation is one row', () {
    expect(y('adewale'), y('abike'));
    expect(y('segun'), y('tunde'));
    expect(y('tolu'), y('kehinde'));
    expect(y('ire') > y('tolu'), isTrue);
  });

  test('married-in spouses sit right next to their partner', () {
    expect(x('funmi') - x('segun'), TreeLayout.cardWidth + TreeLayout.spouseGap);
    expect(x('kunle') - x('bisi'), TreeLayout.cardWidth + TreeLayout.spouseGap);
    expect(layout.marriedIn, containsAll(['funmi', 'kunle', 'yetunde']));
  });

  test('no two cards on a row overlap', () {
    final rows = <double, List<double>>{};
    layout.positions.forEach((_, o) => (rows[o.dy] ??= []).add(o.dx));
    for (final xs in rows.values) {
      xs.sort();
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i] - xs[i - 1] >= TreeLayout.cardWidth, isTrue);
      }
    }
  });

  test('children are centred under their parents', () {
    final parentsMid = (layout.center('segun').dx + layout.center('funmi').dx) / 2;
    final kidsMid = (layout.center('tolu').dx + layout.center('dami').dx) / 2;
    expect((parentsMid - kidsMid).abs() < TreeLayout.cardWidth, isTrue);
  });
}
