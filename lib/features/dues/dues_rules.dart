import 'package:intl/intl.dart';

import '../../data/models.dart';

/// Who is ticked by default for new dues: living relatives who are adults (18+), or whose age
/// isn't known. Pure, so it is unit tested.
List<String> defaultPayers(Iterable<Person> people, {DateTime? today}) {
  final now = today ?? DateTime.now();
  bool adult(Person p) {
    final b = p.birthDate;
    if (b == null) return true;
    var age = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) age--;
    return age >= 18;
  }

  return [for (final p in people) if (p.living && adult(p)) p.id];
}

/// In the app's language (Intl.defaultLocale).
String duesDate(DateTime d) => DateFormat('d MMM y').format(d);

bool isTreasurer(MyFamily f) => f.myRole == 'OWNER' || f.myRole == 'ADMIN';

/// Minor units → what goes in a text field: 2000000 → "20000", 2050 → "20.50".
String editableAmount(int minor) => minor % 100 == 0 ? '${minor ~/ 100}' : '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';
