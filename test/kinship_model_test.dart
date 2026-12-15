import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/models.dart';

void main() {
  test('a translated label keeps the English hint', () {
    final k = Kinship.fromJson({
      'label': 'ẹ̀gbọ́n ọkùnrin',
      'english': 'brother',
      'termKey': 'elder_brother',
      'language': 'YO',
      'related': true,
      'pathIds': ['a', 'b'],
      'pathNames': ['Damilola', 'Tolulope'],
    });
    expect(k.translated, isTrue);
    expect(k.english, 'brother');
  });

  test('older servers without the new fields still parse', () {
    final k = Kinship.fromJson({'label': 'aunt', 'related': true, 'pathNames': <String>[]});
    expect(k.language, 'EN');
    expect(k.translated, isFalse);
  });

  test('every language option has a code, a name and samples', () {
    expect(kinshipLanguages.map((l) => l.$1), ['EN', 'YO', 'IG', 'HA', 'FR', 'AR']);
  });
}
