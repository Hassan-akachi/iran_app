import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/book/book_plan.dart';
import 'package:iran_app/features/person/life_events.dart';
import 'package:iran_app/features/tree/tree_layout.dart';

/// Pa with three wives (the second divorced), children of each, an adopted grandchild and a
/// widow's second husband: the structures from the V17 demo family, small enough to read.
FamilyGraphData compound() {
  Person p(String id, int born, {String gender = 'UNKNOWN', DateTime? died}) => Person(
      id: id, displayName: id, firstName: id, gender: gender, birthDate: DateTime(born), deathDate: died, living: died == null);
  final people = [
    p('pa', 1928, gender: 'MALE', died: DateTime(2004, 8, 2)), p('abike', 1933, gender: 'FEMALE'),
    p('iyabode', 1945, gender: 'FEMALE'), p('ganiyu', 1946, gender: 'MALE'), p('ajoke', 1958, gender: 'FEMALE'),
    p('segun', 1955, gender: 'MALE'), p('femi', 1966, gender: 'MALE'), p('bukola', 1967, gender: 'FEMALE'),
    p('ngozi', 1970, gender: 'FEMALE'), p('wasiu', 1977, gender: 'MALE'), p('deola', 1982, gender: 'FEMALE'),
    p('deji', 1985, gender: 'MALE'), p('dayo', 1998, gender: 'MALE'), p('toyin', 2005, gender: 'FEMALE'),
  ];
  var n = 0;
  Relationship spouse(String a, String b, int year, {String? endReason, DateTime? ended}) => Relationship(
      id: '${n++}', from: a, to: b, type: 'SPOUSE_OF', startDate: DateTime(year), endReason: endReason, endDate: ended);
  Relationship parent(String a, String c, {String kind = 'BIRTH', DateTime? since}) =>
      Relationship(id: '${n++}', from: a, to: c, type: 'PARENT_OF', parentKind: kind, startDate: since);
  final rels = <Relationship>[
    spouse('pa', 'abike', 1952),
    spouse('pa', 'iyabode', 1965, endReason: 'DIVORCED', ended: DateTime(1973, 6, 1)),
    spouse('pa', 'ajoke', 1980, endReason: 'WIDOWED', ended: DateTime(2004, 8, 2)),
    spouse('ganiyu', 'iyabode', 1975),
    spouse('femi', 'ngozi', 1996),
    for (final c in ['segun', 'femi']) ...[parent('pa', c), parent('abike', c)],
    ...[parent('pa', 'bukola'), parent('iyabode', 'bukola')],
    ...[parent('ganiyu', 'wasiu'), parent('iyabode', 'wasiu')],
    for (final c in ['deola', 'deji']) ...[parent('pa', c), parent('ajoke', c)],
    ...[parent('femi', 'dayo'), parent('ngozi', 'dayo')],
    ...[parent('femi', 'toyin', kind: 'ADOPTIVE', since: DateTime(2007, 3, 1)), parent('ngozi', 'toyin', kind: 'ADOPTIVE')],
  ];
  return FamilyGraphData(familyName: 'Ogunleye', generations: 3, people: people, relationships: rels);
}

void main() {
  final g = compound();
  final layout = TreeLayout.compute(g);
  double x(String id) => layout.center(id).dx;
  double y(String id) => layout.positions[id]!.dy;

  group('several wives (crown mode)', () {
    test('Pa sits alone on the top row, centred over his wives, who are on the next row in marriage order', () {
      final rowOf = layout.positions.values.map((o) => o.dy).toSet().toList()..sort();
      expect(y('pa'), rowOf.first);
      expect(layout.positions.entries.where((e) => e.value.dy == y('pa')).map((e) => e.key), ['pa']);
      for (final w in ['abike', 'iyabode', 'ajoke']) {
        expect(y(w), rowOf[1]);
      }
      expect(x('abike') < x('iyabode'), isTrue);
      expect(x('iyabode') < x('ajoke'), isTrue);
      final left = layout.positions.values.map((o) => o.dx).reduce((a, b) => a < b ? a : b);
      final right = layout.positions.values.map((o) => o.dx + TreeLayout.cardWidth).reduce((a, b) => a > b ? a : b);
      expect((x('pa') - (left + right) / 2).abs() < 1, isTrue);
      expect(g.marriageOrder('pa', 'iyabode'), 2);
      expect(g.marriageOrder('abike', 'pa'), isNull); // she had one husband
      expect(layout.founders, {'pa'});
    });

    test('each wife\'s children sit under her, on the row below the wives', () {
      double mid(List<String> ids) => ids.map(x).reduce((a, b) => a + b) / ids.length;
      expect((mid(['deola', 'deji']) - x('ajoke')).abs() < TreeLayout.cardWidth, isTrue);
      expect((x('bukola') - x('iyabode')).abs() < TreeLayout.cardWidth, isTrue);
      expect(y('segun'), y('bukola'));
      expect(y('segun') > y('abike'), isTrue);
      expect(y('dayo') > y('femi'), isTrue); // grandchildren on the row after
      // Abike's children are all left of Iyabode's daughter, who is left of Ajoke's.
      expect(x('femi') < x('bukola'), isTrue);
      expect(x('bukola') < x('deola'), isTrue);
    });

    test('a divorced wife\'s second husband sits beside her, with their son under him', () {
      expect(y('ganiyu'), y('iyabode'));
      expect((x('ganiyu') - x('iyabode')).abs(), TreeLayout.cardWidth + TreeLayout.branchGap);
      expect((x('wasiu') - x('ganiyu')).abs() < TreeLayout.cardWidth, isTrue);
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

    test('Pa reaches each wife by his own lane, ending on a "1st / 2nd / 3rd marriage" pill', () {
      expect(layout.marriages.length, 5);
      expect(layout.marriages.where((m) => m.dashed).length, 1); // the divorce
      final paBottom = y('pa') + TreeLayout.cardHeight;
      final crown = layout.marriages.where((m) => m.points.first.dy == paBottom).toList();
      expect(crown.length, 3);
      for (final lane in crown) {
        expect(lane.points[1].dy > paBottom, isTrue); // runs below his card
        expect(lane.points.last.dy < y('abike'), isTrue); // stops above her card, on the pill
      }
      expect(layout.pills.map((p) => p.order).toList()..sort(), [1, 2, 3]);
      expect(layout.pills.where((p) => p.dashed).length, 1);
      // Lanes on one side are nested: the farther the wife, the higher the lane and the wider the start.
      final left = crown.where((l) => l.points.last.dx < x('pa')).toList()
        ..sort((a, b) => a.points.last.dx.compareTo(b.points.last.dx));
      for (var i = 1; i < left.length; i++) {
        expect(left[i].points[1].dy > left[i - 1].points[1].dy, isTrue);
        expect(left[i].points.first.dx > left[i - 1].points.first.dx, isTrue);
      }
    });

    test('marriage colours follow the order of the marriage', () {
      expect(TreeLayout.marriageColorOrder(g, 'pa', 'abike'), 1);
      expect(TreeLayout.marriageColorOrder(g, 'iyabode', 'pa'), 2);
      expect(TreeLayout.marriageColorOrder(g, 'ajoke', 'pa'), 3);
      expect(TreeLayout.marriageColorOrder(g, 'ganiyu', 'iyabode'), 2); // her 2nd marriage
      expect(TreeLayout.marriageColorOrder(g, 'femi', 'ngozi'), 0); // an only marriage: gold
    });

    test('children come down from their mother, not from Pa\'s card', () {
      final fromPa = layout.connectors.where((l) => l.points.first.dy == y('pa') + TreeLayout.cardHeight);
      expect(fromPa, isEmpty);
    });
  });

  group('adoption', () {
    test('adoptive links are drawn separately, dashed', () {
      expect(layout.raisedLinks, isNotEmpty);
      expect(layout.raisedLinks.every((l) => l.dashed), isTrue);
      expect(layout.connectors.every((l) => !l.dashed), isTrue);
    });

    test('sibling kinds', () {
      expect(g.siblingKind('segun', 'femi'), 'full');
      expect(g.siblingKind('segun', 'bukola'), 'half');
      expect(g.siblingKind('bukola', 'wasiu'), 'half');
      expect(g.siblingKind('dayo', 'toyin'), 'adoptive');
      expect(g.parentKindOf('femi', 'toyin'), 'ADOPTIVE');
    });
  });

  group('life timeline', () {
    test('a divorce, a widowhood and an adoption', () {
      final pa = buildLifeEvents(g, g.byId['pa']!, const []).map((e) => e.title).toList();
      expect(pa, contains('Married iyabode'));
      expect(pa, contains('Divorced from iyabode'));
      expect(pa.indexOf('Married iyabode') < pa.indexOf('Divorced from iyabode'), isTrue);

      final femi = buildLifeEvents(g, g.byId['femi']!, const []).map((e) => e.title).toList();
      expect(femi, contains('Adopted toyin'));
      expect(femi, isNot(contains('Daughter toyin was born')));
    });
  });

  test('the family book names both families of an adopted child', () {
    expect(parentage(g, g.byId['toyin']!), 'Adopted daughter of femi and ngozi');
    expect(parentage(g, g.byId['bukola']!), 'Daughter of pa and iyabode');
  });
}
