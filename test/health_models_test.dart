import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';

void main() {
  test('health summary parses the API shape', () {
    final h = HealthSummary.fromJson({
      'personId': 'p8',
      'personName': 'Tolulope Ogunleye',
      'isMe': true,
      'claimed': true,
      'canAdd': true,
      'genotype': 'AS',
      'bloodGroup': 'O+',
      'records': [
        {'id': 'r1', 'category': 'GENOTYPE', 'name': 'AS', 'hereditary': false, 'visibility': 'CLOSE_FAMILY', 'canEdit': true, 'version': 0},
        {'id': 'r2', 'category': 'ALLERGY', 'name': 'Penicillin', 'visibility': 'ONLY_ME', 'canEdit': true, 'version': 2},
      ],
      'patterns': [
        {
          'condition': 'Hypertension',
          'relatives': [
            {'personId': 'p3', 'name': 'Olusegun', 'relation': 'father'},
            {'personId': 'p1', 'name': 'Pa Adewale', 'relation': 'grandfather'},
          ],
        },
      ],
      'couples': [
        {'spouseId': 'p9', 'spouseName': 'Yetunde', 'spouseGenotype': 'AS', 'childOdds': {'AA': 25, 'AS': 50, 'SS': 25}, 'sickleCellPercent': 25},
      ],
    });
    expect(h.single(HealthCategory.genotype)?.name, 'AS');
    expect(h.records[1].category, HealthCategory.allergy);
    expect(h.records[1].visibility, HealthVisibility.onlyMe);
    expect(h.patterns.single.relatives.map((r) => r.relation), ['father', 'grandfather']);
    expect(h.couples.single.childOdds.keys, ['AA', 'AS', 'SS']);
    expect(h.couples.single.sickleCellPercent, 25);
  });

  test('every category round-trips through its API name', () {
    for (final c in HealthCategory.values) {
      expect(HealthCategory.fromApi(c.api), c);
    }
    expect(HealthVisibility.fromApi('FAMILY'), HealthVisibility.family);
  });
}
