import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/data/community_models.dart';
import 'package:iran_app/data/models.dart';
import 'package:iran_app/features/dues/dues_rules.dart';

void main() {
  test('money is formatted from minor units without rounding', () {
    expect(formatMoney(2000000, 'NGN'), '₦20,000');
    expect(formatMoney(2050, 'GBP'), '£20.50');
    expect(formatMoney(5, 'USD'), '\$0.05');
    expect(formatMoney(123456789, 'NGN'), '₦1,234,567.89');
    expect(formatMoney(100, 'XOF'), 'XOF 1');
  });

  test('typed amounts parse to minor units', () {
    expect(parseMoney('20,000'), 2000000);
    expect(parseMoney('₦20000.5'), 2000050);
    expect(parseMoney('0.1'), 10);
    expect(parseMoney('0'), isNull);
    expect(parseMoney('abc'), isNull);
    expect(parseMoney('1.234'), isNull);
    expect(editableAmount(2000000), '20000');
    expect(editableAmount(2050), '20.50');
    expect(parseMoney(editableAmount(2050)), 2050);
  });

  test('default payers: living adults, and people whose age is unknown', () {
    Person p(String id, {DateTime? born, bool living = true}) =>
        Person(id: id, displayName: id, firstName: id, gender: 'MALE', living: living, birthDate: born);
    final today = DateTime(2026, 12, 15);
    expect(
      defaultPayers([
        p('adult', born: DateTime(1990)),
        p('child', born: DateTime(2015)),
        p('turns18tomorrow', born: DateTime(2008, 12, 16)),
        p('unknown'),
        p('late', born: DateTime(1930), living: false),
      ], today: today),
      ['adult', 'unknown'],
    );
  });

  test('dues JSON', () {
    final d = Dues.fromJson({
      'id': 'd1', 'title': 'Reunion', 'amountMinor': 2000000, 'currency': 'NGN', 'dueDate': '2026-12-01',
      'visibility': 'FAMILY', 'closed': false, 'expectedMinor': 4000000, 'collectedMinor': 2500000,
      'outstandingMinor': 1500000, 'percent': 62, 'paidCount': 1, 'payerCount': 2, 'myStatus': 'PART',
      'canManage': true, 'version': 3,
      'payers': [
        {'personId': 'p1', 'name': 'Bisi', 'paidMinor': 500000, 'outstandingMinor': 1500000, 'status': 'PART', 'me': true,
         'payments': [{'id': 'x', 'amountMinor': 500000, 'paidOn': '2026-11-02', 'method': 'CASH'}]},
      ],
    });
    expect(d.myStatus, PayStatus.part);
    expect(d.payers.single.payments.single.amountMinor, 500000);
    expect(d.overdue, isTrue);
  });
}
