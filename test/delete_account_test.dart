import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/features/settings/delete_account.dart';

void main() {
  test('needs the exact word and a password', () {
    expect(canDeleteAccount('DELETE', 'secret'), isTrue);
    expect(canDeleteAccount(' DELETE ', 'secret'), isTrue);
    expect(canDeleteAccount('delete', 'secret'), isFalse);
    expect(canDeleteAccount('DELET', 'secret'), isFalse);
    expect(canDeleteAccount('DELETE', ''), isFalse);
  });
}
