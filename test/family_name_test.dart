import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/features/tree/tree_style.dart';

void main() {
  test('titles that add "family" do not say it twice', () {
    expect(familyShortName('Ogunleye family'), 'Ogunleye');
    expect(familyShortName('Ogunleye Family'), 'Ogunleye');
    expect(familyShortName('Ogunleye'), 'Ogunleye');
    expect(familyShortName('Family'), 'Family'); // nothing left: keep the name as it is
    expect(familyShortName('Familyton'), 'Familyton');
  });
}
